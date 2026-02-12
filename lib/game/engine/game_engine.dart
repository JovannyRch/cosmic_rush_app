import 'package:cosmic_rush/game/models/game_config.dart';
import 'package:cosmic_rush/game/models/game_state.dart';

/// Motor central de Cosmic Rush.
///
/// Contiene toda la lógica de juego separada del renderizado.
/// Se actualiza llamando [update] cada frame con el delta time.
class GameEngine {
  // ── Estado ──────────────────────────────────────────────
  GamePhase phase = GamePhase.idle;
  GameMode mode = GameMode.oneMinute;

  // ── Variables de física ─────────────────────────────────
  double velocity = 0;
  double distance = 0;
  double score = 0;

  // ── Combo ───────────────────────────────────────────────
  int combo = 0;
  int maxCombo = 0;
  double multiplier = GameConfig.baseMultiplier;
  DateTime? _lastTapTime;

  // ── Tiempo ──────────────────────────────────────────────
  double elapsedSeconds = 0;
  int countdownValue = 3;

  // ── Anti-cheat: taps por segundo ────────────────────────
  final List<DateTime> _tapTimestamps = [];
  int totalTaps = 0;
  double maxVelocityReached = 0;

  // ── Ghost recording ────────────────────────────────────
  /// Snapshots de velocidad cada 0.5s para reconstruir el ghost.
  final List<double> velocitySnapshots = [];
  double _snapshotAccum = 0;

  // ── Callbacks ───────────────────────────────────────────
  void Function()? onGameOver;

  /// Callback disparado cuando el combo se pierde (pasa de >0 a 0).
  /// Permite al UI mostrar opción de recuperación.
  void Function()? onComboLost;

  // ── Reward state ───────────────────────────────────────
  /// Si el score fue duplicado mediante un rewarded ad.
  bool scoreMultiplied = false;

  /// Si se aplicó un boost inicial.
  bool initialBoosted = false;

  /// Si ya se ofreció recuperar combo en esta partida.
  bool comboRecoveryUsed = false;

  // ═══════════════════════════════════════════════════════
  // API pública
  // ═══════════════════════════════════════════════════════

  /// Inicia una partida con el modo seleccionado.
  void startGame(GameMode selectedMode) {
    mode = selectedMode;
    velocity = 0;
    distance = 0;
    score = 0;
    combo = 0;
    maxCombo = 0;
    multiplier = GameConfig.baseMultiplier;
    elapsedSeconds = 0;
    countdownValue = 3;
    _lastTapTime = null;
    _tapTimestamps.clear();
    totalTaps = 0;
    maxVelocityReached = 0;
    velocitySnapshots.clear();
    _snapshotAccum = 0;
    scoreMultiplied = false;
    initialBoosted = false;
    comboRecoveryUsed = false;
    phase = GamePhase.countdown;
  }

  /// Registra un tap del jugador.
  void onTap() {
    if (phase != GamePhase.playing) return;

    final now = DateTime.now();

    // Anti-cheat: limitar taps por segundo
    _tapTimestamps.add(now);
    _tapTimestamps.removeWhere((t) => now.difference(t).inMilliseconds > 1000);
    if (_tapTimestamps.length > GameConfig.maxTapsPerSecond) return;

    // Combo
    if (_lastTapTime != null) {
      final diff = now.difference(_lastTapTime!).inMilliseconds;
      if (diff <= GameConfig.comboTimeoutMs) {
        combo++;
      } else {
        combo = 1;
      }
    } else {
      combo = 1;
    }

    if (combo > maxCombo) maxCombo = combo;
    _lastTapTime = now;
    _updateMultiplier();

    // Física
    totalTaps++;
    velocity += GameConfig.tapImpulse;
    if (velocity > GameConfig.maxVelocity) {
      velocity = GameConfig.maxVelocity;
    }
    if (velocity > maxVelocityReached) {
      maxVelocityReached = velocity;
    }
  }

  /// Actualiza el motor. Llamar cada frame con [dt] en segundos.
  void update(double dt) {
    switch (phase) {
      case GamePhase.idle:
      case GamePhase.finished:
        return;

      case GamePhase.countdown:
        _updateCountdown(dt);
        return;

      case GamePhase.playing:
        _updatePlaying(dt);
    }
  }

  /// Porcentaje de tiempo restante (0.0 – 1.0). Solo para modos con duración.
  double get timeRemainingRatio {
    if (!mode.hasDuration) return 1.0;
    final total = mode.duration!.inSeconds.toDouble();
    return ((total - elapsedSeconds) / total).clamp(0.0, 1.0);
  }

  /// Segundos restantes formateados.
  String get timeRemainingFormatted {
    if (!mode.hasDuration) return '';
    final remaining = (mode.duration!.inSeconds - elapsedSeconds).ceil();
    if (remaining < 0) return '0:00';
    final m = remaining ~/ 60;
    final s = remaining % 60;
    return '$m:${s.toString().padLeft(2, '0')}';
  }

  /// Intensidad del combo normalizada (0.0 – 1.0).
  double get comboIntensity => (combo / 50).clamp(0.0, 1.0);

  /// Velocidad normalizada (0.0 – 1.0).
  double get velocityNormalized =>
      (velocity / GameConfig.maxVelocity).clamp(0.0, 1.0);

  // ── Reward API ─────────────────────────────────────────

  /// Duplica el score actual. Solo se puede usar una vez por partida.
  void multiplyScore() {
    if (scoreMultiplied || phase != GamePhase.finished) return;
    score *= 2;
    scoreMultiplied = true;
  }

  /// Recupera el combo al nivel máximo alcanzado.
  /// Solo funciona durante la partida y una vez por partida.
  void recoverCombo() {
    if (phase != GamePhase.playing || comboRecoveryUsed) return;
    combo = maxCombo > 0 ? maxCombo : 10;
    _lastTapTime = DateTime.now();
    _updateMultiplier();
    comboRecoveryUsed = true;
  }

  /// Aplica un boost de velocidad inicial. Solo al inicio de la partida.
  void applyInitialBoost() {
    if (initialBoosted) return;
    velocity = GameConfig.maxVelocity * 0.5;
    combo = 5;
    _lastTapTime = DateTime.now();
    _updateMultiplier();
    initialBoosted = true;
  }

  // ═══════════════════════════════════════════════════════
  // Internos
  // ═══════════════════════════════════════════════════════

  double _countdownAccum = 0;

  void _updateCountdown(double dt) {
    _countdownAccum += dt;
    if (_countdownAccum >= 1.0) {
      _countdownAccum -= 1.0;
      countdownValue--;
      if (countdownValue <= 0) {
        phase = GamePhase.playing;
      }
    }
  }

  void _updatePlaying(double dt) {
    // Combo timeout
    if (_lastTapTime != null) {
      final diff = DateTime.now().difference(_lastTapTime!).inMilliseconds;
      if (diff > GameConfig.comboTimeoutMs) {
        final hadCombo = combo >= 3;
        combo = 0;
        _updateMultiplier();

        // Notificar pérdida de combo para ofrecer recuperación
        if (hadCombo && !comboRecoveryUsed) {
          onComboLost?.call();
        }
      }
    }

    // Drag
    final drag = GameConfig.baseDrag + velocity * GameConfig.dragFactor;
    velocity -= drag * dt;
    if (velocity < GameConfig.minVelocity) {
      velocity = GameConfig.minVelocity;
    }

    // Distancia & score
    distance += velocity * dt;
    score += velocity * multiplier * dt;

    // Tiempo
    elapsedSeconds += dt;

    // Ghost snapshot cada 0.5s
    _snapshotAccum += dt;
    if (_snapshotAccum >= 0.5) {
      _snapshotAccum -= 0.5;
      velocitySnapshots.add(velocity);
    }

    // ¿Fin de partida?
    if (mode.hasDuration && elapsedSeconds >= mode.duration!.inSeconds) {
      phase = GamePhase.finished;
      onGameOver?.call();
    }
  }

  void _updateMultiplier() {
    multiplier = (GameConfig.baseMultiplier +
            combo * GameConfig.comboMultiplierStep)
        .clamp(GameConfig.baseMultiplier, GameConfig.maxMultiplier);
  }
}
