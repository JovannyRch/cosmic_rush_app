import 'package:cloud_firestore/cloud_firestore.dart';

/// Modelo de ghost: snapshot de un run para competir contra.
class GhostRun {
  final String id;
  final String oddballs;
  final String displayName;
  final String countryCode;
  final double score;
  final int maxCombo;
  final String gameMode;

  /// Lista de velocidades muestreadas cada 0.5s durante el run.
  /// Permite reconstruir la "carrera" del ghost.
  final List<double> velocitySnapshots;

  final DateTime createdAt;

  const GhostRun({
    required this.id,
    required this.oddballs,
    required this.displayName,
    required this.countryCode,
    required this.score,
    required this.maxCombo,
    required this.gameMode,
    required this.velocitySnapshots,
    required this.createdAt,
  });

  factory GhostRun.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data()! as Map<String, dynamic>;
    return GhostRun(
      id: doc.id,
      oddballs: data['uid'] as String? ?? '',
      displayName: data['displayName'] as String? ?? 'Ghost',
      countryCode: data['countryCode'] as String? ?? '',
      score: (data['score'] as num?)?.toDouble() ?? 0,
      maxCombo: (data['maxCombo'] as num?)?.toInt() ?? 0,
      gameMode: data['gameMode'] as String? ?? 'oneMinute',
      velocitySnapshots:
          ((data['velocitySnapshots'] as List<dynamic>?) ?? [])
              .map((e) => (e as num).toDouble())
              .toList(),
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() => {
    'uid': oddballs,
    'displayName': displayName,
    'countryCode': countryCode,
    'score': score,
    'maxCombo': maxCombo,
    'gameMode': gameMode,
    'velocitySnapshots': velocitySnapshots,
    'createdAt': FieldValue.serverTimestamp(),
  };
}
