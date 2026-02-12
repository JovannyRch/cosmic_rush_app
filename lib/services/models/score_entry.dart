import 'package:cloud_firestore/cloud_firestore.dart';

/// Período del leaderboard.
enum LeaderboardPeriod {
  daily,
  weekly,
  allTime;

  /// Nombre de la colección en Firestore.
  String get collectionName => switch (this) {
    daily => 'leaderboard_daily',
    weekly => 'leaderboard_weekly',
    allTime => 'leaderboard_all_time',
  };
}

/// Modelo de un score en el leaderboard.
class ScoreEntry {
  final String id;
  final String oddballs;
  final String displayName;
  final String countryCode;
  final double score;
  final int maxCombo;
  final double distance;
  final String gameMode;
  final int durationSeconds;
  final int totalTaps;
  final double maxVelocity;
  final DateTime createdAt;
  final String periodKey; // ej: "2026-02-12" o "2026-W07"

  const ScoreEntry({
    required this.id,
    required this.oddballs,
    required this.displayName,
    required this.countryCode,
    required this.score,
    required this.maxCombo,
    required this.distance,
    required this.gameMode,
    required this.durationSeconds,
    required this.totalTaps,
    required this.maxVelocity,
    required this.createdAt,
    required this.periodKey,
  });

  /// Crea desde un documento de Firestore.
  factory ScoreEntry.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data()! as Map<String, dynamic>;
    return ScoreEntry(
      id: doc.id,
      oddballs: data['uid'] as String? ?? '',
      displayName: data['displayName'] as String? ?? 'Anon',
      countryCode: data['countryCode'] as String? ?? '',
      score: (data['score'] as num?)?.toDouble() ?? 0,
      maxCombo: (data['maxCombo'] as num?)?.toInt() ?? 0,
      distance: (data['distance'] as num?)?.toDouble() ?? 0,
      gameMode: data['gameMode'] as String? ?? 'oneMinute',
      durationSeconds: (data['durationSeconds'] as num?)?.toInt() ?? 0,
      totalTaps: (data['totalTaps'] as num?)?.toInt() ?? 0,
      maxVelocity: (data['maxVelocity'] as num?)?.toDouble() ?? 0,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      periodKey: data['periodKey'] as String? ?? '',
    );
  }

  /// Convierte a mapa para Firestore.
  Map<String, dynamic> toFirestore() => {
    'uid': oddballs,
    'displayName': displayName,
    'countryCode': countryCode,
    'score': score,
    'maxCombo': maxCombo,
    'distance': distance,
    'gameMode': gameMode,
    'durationSeconds': durationSeconds,
    'totalTaps': totalTaps,
    'maxVelocity': maxVelocity,
    'createdAt': FieldValue.serverTimestamp(),
    'periodKey': periodKey,
  };
}
