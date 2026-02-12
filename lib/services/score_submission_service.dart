import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cosmic_rush/game/engine/game_engine.dart';
import 'package:cosmic_rush/services/anti_cheat_validator.dart';
import 'package:cosmic_rush/services/auth_service.dart';
import 'package:cosmic_rush/services/ghost_service.dart';
import 'package:cosmic_rush/services/leaderboard_service.dart';
import 'package:cosmic_rush/services/models/ghost_run.dart';
import 'package:cosmic_rush/services/models/score_entry.dart';

/// Orquesta el envío de scores al final de cada partida.
///
/// Valida anti-cheat → guarda score → guarda ghost.
class ScoreSubmissionService {
  ScoreSubmissionService._();
  static final instance = ScoreSubmissionService._();

  final _auth = AuthService.instance;
  final _leaderboard = LeaderboardService.instance;
  final _ghost = GhostService.instance;

  bool _submitting = false;

  /// Envía los resultados de una partida terminada.
  /// Retorna `true` si se guardó exitosamente.
  Future<bool> submitRun(GameEngine engine) async {
    if (_submitting) return false;
    _submitting = true;

    try {
      final uid = _auth.uid;
      if (uid == null) return false;

      final gameModeName = engine.mode.name;

      // 1. Validar anti-cheat en cliente
      final validation = AntiCheatValidator.validate(
        score: engine.score,
        distance: engine.distance,
        totalTaps: engine.totalTaps,
        durationSeconds: engine.elapsedSeconds.toInt(),
        maxVelocity: engine.maxVelocityReached,
        maxCombo: engine.maxCombo,
        gameMode: gameModeName,
      );

      if (!validation.isValid) {
        // Score inválido, no enviar
        return false;
      }

      // 2. Crear entry
      final entry = ScoreEntry(
        id: '',
        oddballs: uid,
        displayName: _auth.currentUser?.displayName ?? 'Anon',
        countryCode: '', // TODO: detectar país del dispositivo
        score: engine.score,
        maxCombo: engine.maxCombo,
        distance: engine.distance,
        gameMode: gameModeName,
        durationSeconds: engine.elapsedSeconds.toInt(),
        totalTaps: engine.totalTaps,
        maxVelocity: engine.maxVelocityReached,
        createdAt: DateTime.now(),
        periodKey: '',
      );

      // 3. Enviar a leaderboards
      await _leaderboard.submitScore(entry);

      // 4. Guardar ghost
      if (engine.velocitySnapshots.isNotEmpty) {
        final ghost = GhostRun(
          id: '',
          oddballs: uid,
          displayName: _auth.currentUser?.displayName ?? 'Ghost',
          countryCode: '',
          score: engine.score,
          maxCombo: engine.maxCombo,
          gameMode: gameModeName,
          velocitySnapshots: List.from(engine.velocitySnapshots),
          createdAt: DateTime.now(),
        );
        await _ghost.saveGhostRun(ghost);
      }

      return true;
    } on FirebaseException {
      // Silenciar errores de red – el score se pierde
      return false;
    } finally {
      _submitting = false;
    }
  }
}
