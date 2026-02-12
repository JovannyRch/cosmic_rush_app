/// Configuración central del juego.
/// Todos los valores tunables están aquí para facilitar el balanceo.
class GameConfig {
  const GameConfig._();

  // ── Física ──────────────────────────────────────────────
  /// Impulso que se suma a velocity por cada tap.
  static const double tapImpulse = 12.0;

  /// Drag base que se reste cada frame (por segundo).
  static const double baseDrag = 4.0;

  /// Drag extra que se acumula con la velocidad.
  static const double dragFactor = 0.02;

  /// Velocidad máxima permitida.
  static const double maxVelocity = 300.0;

  /// Velocidad mínima (nunca baja de 0).
  static const double minVelocity = 0.0;

  // ── Combo ───────────────────────────────────────────────
  /// Tiempo máximo entre taps para mantener combo (ms).
  static const int comboTimeoutMs = 800;

  /// Multiplicador base sin combo.
  static const double baseMultiplier = 1.0;

  /// Incremento de multiplicador por cada punto de combo.
  static const double comboMultiplierStep = 0.05;

  /// Multiplicador máximo alcanzable.
  static const double maxMultiplier = 5.0;

  // ── Taps por segundo (anti-cheat) ──────────────────────
  /// Máximo de taps permitidos por segundo.
  static const int maxTapsPerSecond = 15;

  // ── Modos de juego (duración en segundos) ──────────────
  static const int mode1MinSeconds = 60;
  static const int mode3MinSeconds = 180;

  // ── Visual ─────────────────────────────────────────────
  /// Cantidad de estrellas visibles en pantalla.
  static const int starCount = 120;

  /// Velocidad base de scroll de estrellas (px/s).
  static const double starBaseSpeed = 30.0;

  /// Radio del punto del jugador.
  static const double playerRadius = 6.0;

  /// Radio máximo del glow.
  static const double playerMaxGlowRadius = 40.0;

  /// Longitud máxima del trail (puntos).
  static const int playerTrailLength = 20;
}
