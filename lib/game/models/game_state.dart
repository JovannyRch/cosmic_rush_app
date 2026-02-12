/// Estado del juego.
enum GamePhase {
  /// Esperando que el jugador inicie.
  idle,

  /// Conteo regresivo antes de empezar.
  countdown,

  /// En juego.
  playing,

  /// Partida terminada.
  finished,
}

/// Modos de juego disponibles.
enum GameMode {
  oneMinute(duration: Duration(minutes: 1), label: '1 MIN'),
  threeMinutes(duration: Duration(minutes: 3), label: '3 MIN'),
  infinite(duration: null, label: '∞');

  const GameMode({required this.duration, required this.label});
  final Duration? duration;
  final String label;

  bool get hasDuration => duration != null;
}
