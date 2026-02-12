import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cosmic_rush/services/models/ghost_run.dart';

/// Servicio de ghosts.
///
/// Estructura en Firestore:
/// ```
/// ghosts/{docId} → GhostRun
/// ```
///
/// Los ghosts son los mejores runs guardados. Cuando el jugador
/// se acerca a un score similar, aparece el ghost en pantalla.
class GhostService {
  GhostService._();
  static final instance = GhostService._();

  final _firestore = FirebaseFirestore.instance;
  static const _collection = 'ghosts';

  /// Guarda un ghost run. Solo se guarda si supera al anterior del usuario.
  Future<void> saveGhostRun(GhostRun ghost) async {
    final collection = _firestore.collection(_collection);

    // Buscar ghost existente del usuario para este modo
    final existing =
        await collection
            .where('uid', isEqualTo: ghost.oddballs)
            .where('gameMode', isEqualTo: ghost.gameMode)
            .limit(1)
            .get();

    if (existing.docs.isEmpty) {
      await collection.add(ghost.toFirestore());
    } else {
      final existingScore =
          (existing.docs.first.data()['score'] as num?)?.toDouble() ?? 0;
      if (ghost.score > existingScore) {
        await existing.docs.first.reference.update(ghost.toFirestore());
      }
    }
  }

  /// Obtiene ghosts cercanos al score target para mostrar durante el juego.
  ///
  /// Devuelve ghosts con score entre [targetScore - margin] y [targetScore + margin].
  Future<List<GhostRun>> getNearbyGhosts({
    required double targetScore,
    required String gameMode,
    double margin = 500,
    int limit = 3,
  }) async {
    final collection = _firestore.collection(_collection);

    final snapshot =
        await collection
            .where('gameMode', isEqualTo: gameMode)
            .where('score', isGreaterThanOrEqualTo: targetScore - margin)
            .where('score', isLessThanOrEqualTo: targetScore + margin)
            .orderBy('score')
            .limit(limit)
            .get();

    return snapshot.docs.map((doc) => GhostRun.fromFirestore(doc)).toList();
  }

  /// Obtiene los top ghosts globales (para mostrar como rivales).
  Future<List<GhostRun>> getTopGhosts({
    required String gameMode,
    int limit = 10,
  }) async {
    final snapshot =
        await _firestore
            .collection(_collection)
            .where('gameMode', isEqualTo: gameMode)
            .orderBy('score', descending: true)
            .limit(limit)
            .get();

    return snapshot.docs.map((doc) => GhostRun.fromFirestore(doc)).toList();
  }
}
