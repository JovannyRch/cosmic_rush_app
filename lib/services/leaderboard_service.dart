import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cosmic_rush/services/models/score_entry.dart';

/// Servicio de leaderboard con soporte para períodos diario, semanal e histórico.
///
/// Estructura en Firestore:
/// ```
/// leaderboard_daily/{docId}    → ScoreEntry (periodKey: "2026-02-12")
/// leaderboard_weekly/{docId}   → ScoreEntry (periodKey: "2026-W07")
/// leaderboard_all_time/{docId} → ScoreEntry
/// ```
class LeaderboardService {
  LeaderboardService._();
  static final instance = LeaderboardService._();

  final _firestore = FirebaseFirestore.instance;

  // ── Keys de período ────────────────────────────────────
  /// Genera la key del día actual: "2026-02-12"
  String get _dailyKey {
    final now = DateTime.now().toUtc();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }

  /// Genera la key de la semana actual ISO: "2026-W07"
  String get _weeklyKey {
    final now = DateTime.now().toUtc();
    final dayOfYear = now.difference(DateTime.utc(now.year)).inDays + 1;
    final weekNumber = ((dayOfYear - now.weekday + 10) / 7).floor();
    return '${now.year}-W${weekNumber.toString().padLeft(2, '0')}';
  }

  // ── Enviar score ───────────────────────────────────────

  /// Envía un score a los 3 leaderboards.
  /// Solo guarda si es mejor que el record existente del usuario en ese período.
  Future<void> submitScore(ScoreEntry entry) async {
    final batch = _firestore.batch();

    // Daily
    await _submitToPeriod(
      batch: batch,
      period: LeaderboardPeriod.daily,
      entry: entry,
      periodKey: _dailyKey,
    );

    // Weekly
    await _submitToPeriod(
      batch: batch,
      period: LeaderboardPeriod.weekly,
      entry: entry,
      periodKey: _weeklyKey,
    );

    // All time
    await _submitToPeriod(
      batch: batch,
      period: LeaderboardPeriod.allTime,
      entry: entry,
      periodKey: 'all_time',
    );

    await batch.commit();
  }

  Future<void> _submitToPeriod({
    required WriteBatch batch,
    required LeaderboardPeriod period,
    required ScoreEntry entry,
    required String periodKey,
  }) async {
    final collection = _firestore.collection(period.collectionName);

    // Buscar si ya existe un score del usuario en este período
    final existing =
        await collection
            .where('uid', isEqualTo: entry.oddballs)
            .where('periodKey', isEqualTo: periodKey)
            .where('gameMode', isEqualTo: entry.gameMode)
            .limit(1)
            .get();

    final data =
        ScoreEntry(
          id: entry.id,
          oddballs: entry.oddballs,
          displayName: entry.displayName,
          countryCode: entry.countryCode,
          score: entry.score,
          maxCombo: entry.maxCombo,
          distance: entry.distance,
          gameMode: entry.gameMode,
          durationSeconds: entry.durationSeconds,
          totalTaps: entry.totalTaps,
          maxVelocity: entry.maxVelocity,
          createdAt: entry.createdAt,
          periodKey: periodKey,
        ).toFirestore();

    if (existing.docs.isEmpty) {
      batch.set(collection.doc(), data);
    } else {
      final existingScore =
          (existing.docs.first.data()['score'] as num?)?.toDouble() ?? 0;
      if (entry.score > existingScore) {
        batch.update(existing.docs.first.reference, data);
      }
    }
  }

  // ── Obtener leaderboard ────────────────────────────────

  /// Obtiene el top N del leaderboard para un período y modo.
  Future<List<ScoreEntry>> getTopScores({
    required LeaderboardPeriod period,
    required String gameMode,
    int limit = 50,
  }) async {
    String? periodKey;
    if (period == LeaderboardPeriod.daily) periodKey = _dailyKey;
    if (period == LeaderboardPeriod.weekly) periodKey = _weeklyKey;

    Query query = _firestore
        .collection(period.collectionName)
        .where('gameMode', isEqualTo: gameMode);

    if (periodKey != null) {
      query = query.where('periodKey', isEqualTo: periodKey);
    }

    final snapshot =
        await query.orderBy('score', descending: true).limit(limit).get();

    return snapshot.docs.map((doc) => ScoreEntry.fromFirestore(doc)).toList();
  }

  /// Obtiene la posición del usuario actual en el leaderboard.
  Future<int?> getUserRank({
    required LeaderboardPeriod period,
    required String uid,
    required String gameMode,
  }) async {
    String? periodKey;
    if (period == LeaderboardPeriod.daily) periodKey = _dailyKey;
    if (period == LeaderboardPeriod.weekly) periodKey = _weeklyKey;

    // Obtener el score del usuario
    Query userQuery = _firestore
        .collection(period.collectionName)
        .where('uid', isEqualTo: uid)
        .where('gameMode', isEqualTo: gameMode);

    if (periodKey != null) {
      userQuery = userQuery.where('periodKey', isEqualTo: periodKey);
    }

    final userSnapshot = await userQuery.limit(1).get();
    if (userSnapshot.docs.isEmpty) return null;

    final userScore =
        (userSnapshot.docs.first.data() as Map<String, dynamic>?)?['score']
            as num? ??
        0;

    // Contar cuántos scores hay por encima
    Query countQuery = _firestore
        .collection(period.collectionName)
        .where('gameMode', isEqualTo: gameMode)
        .where('score', isGreaterThan: userScore);

    if (periodKey != null) {
      countQuery = countQuery.where('periodKey', isEqualTo: periodKey);
    }

    final countSnapshot = await countQuery.count().get();
    return (countSnapshot.count ?? 0) + 1;
  }

  /// Obtiene scores cercanos al score dado (para sistema ghost).
  Future<List<ScoreEntry>> getNearbyScores({
    required double targetScore,
    required String gameMode,
    int range = 3,
  }) async {
    // Scores justo por encima
    final above =
        await _firestore
            .collection(LeaderboardPeriod.allTime.collectionName)
            .where('gameMode', isEqualTo: gameMode)
            .where('score', isGreaterThanOrEqualTo: targetScore)
            .orderBy('score')
            .limit(range)
            .get();

    // Scores justo por debajo
    final below =
        await _firestore
            .collection(LeaderboardPeriod.allTime.collectionName)
            .where('gameMode', isEqualTo: gameMode)
            .where('score', isLessThan: targetScore)
            .orderBy('score', descending: true)
            .limit(range)
            .get();

    return [
      ...above.docs.map((d) => ScoreEntry.fromFirestore(d)),
      ...below.docs.map((d) => ScoreEntry.fromFirestore(d)),
    ];
  }
}
