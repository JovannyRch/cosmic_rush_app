import 'dart:math';
import 'dart:ui';

import 'package:cosmic_rush/game/models/game_config.dart';

/// Renderiza el punto de energía del jugador con glow dinámico,
/// pulso sutil, estela y partículas de energía.
class PlayerRenderer {
  PlayerRenderer();

  /// Posición fija del jugador (se calcula respecto al tamaño de pantalla).
  Offset position(Size screenSize) =>
      Offset(screenSize.width / 2, screenSize.height * 0.65);

  // ── Trail ───────────────────────────────────────────────
  final List<Offset> _trail = [];

  /// Acumulador de tiempo para animación de pulso.
  double _pulseTime = 0;

  /// Actualiza la estela y tiempo de pulso. Se llama cada frame.
  void updateTrail(Size screenSize, {double dt = 0}) {
    _pulseTime += dt;
    final pos = position(screenSize);
    _trail.insert(0, pos);
    if (_trail.length > GameConfig.playerTrailLength) {
      _trail.removeLast();
    }
  }

  /// Reinicia la estela.
  void reset() {
    _trail.clear();
    _pulseTime = 0;
  }

  /// Dibuja el jugador completo: trail → glow → anillo → punto.
  void paint(
    Canvas canvas,
    Size size, {
    required double comboIntensity,
    required double velocityNormalized,
  }) {
    final pos = position(size);

    _paintTrail(canvas, comboIntensity, velocityNormalized);
    _paintGlow(canvas, pos, comboIntensity, velocityNormalized);
    _paintPulseRing(canvas, pos, comboIntensity);
    _paintCore(canvas, pos, comboIntensity);
  }

  // ── Trail con gradiente y ancho dinámico ──
  void _paintTrail(
    Canvas canvas,
    double comboIntensity,
    double velocityNormalized,
  ) {
    if (_trail.length < 2) return;

    final paint =
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round;

    for (int i = 1; i < _trail.length; i++) {
      final t = 1.0 - (i / _trail.length);

      // Ancho del trail escala con velocidad
      paint.strokeWidth =
          GameConfig.playerRadius * t * (0.6 + velocityNormalized * 0.6);

      // Color con tinte cian según combo
      final cyan = (comboIntensity * 0.6).clamp(0.0, 1.0);
      paint.color = Color.fromRGBO(
        (255 * (1 - cyan * 0.3)).round(),
        (255 * (1 - cyan * 0.1)).round(),
        255,
        t * 0.25 * (0.5 + comboIntensity * 0.5),
      );
      canvas.drawLine(_trail[i - 1], _trail[i], paint);
    }
  }

  // ── Glow mejorado con múltiples capas ──
  void _paintGlow(
    Canvas canvas,
    Offset pos,
    double comboIntensity,
    double velocityNormalized,
  ) {
    // Pulso sutil en el glow
    final pulse = sin(_pulseTime * 3.0) * 0.08 + 1.0;

    final glowRadius =
        (GameConfig.playerRadius +
            (GameConfig.playerMaxGlowRadius - GameConfig.playerRadius) *
                comboIntensity) *
        pulse;

    // Capa exterior difusa
    final outerGlow =
        Paint()
          ..shader = Gradient.radial(
            pos,
            glowRadius * 1.4,
            [
              Color.fromRGBO(140, 200, 255, 0.12 + comboIntensity * 0.15),
              Color.fromRGBO(100, 160, 255, 0.03),
              const Color.fromRGBO(100, 160, 255, 0.0),
            ],
            [0.0, 0.6, 1.0],
          )
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12);
    canvas.drawCircle(pos, glowRadius * 1.4, outerGlow);

    // Capa principal
    final mainGlow =
        Paint()
          ..shader = Gradient.radial(
            pos,
            glowRadius,
            [
              Color.fromRGBO(180, 220, 255, 0.35 + comboIntensity * 0.35),
              Color.fromRGBO(100, 160, 255, 0.08),
              const Color.fromRGBO(100, 160, 255, 0.0),
            ],
            [0.0, 0.5, 1.0],
          )
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
    canvas.drawCircle(pos, glowRadius, mainGlow);

    // Glow interior cálido con combo alto
    if (comboIntensity > 0.15) {
      final innerPaint =
          Paint()
            ..shader = Gradient.radial(pos, GameConfig.playerRadius * 3.5, [
              Color.fromRGBO(220, 240, 255, 0.4 * comboIntensity),
              const Color.fromRGBO(255, 255, 255, 0.0),
            ])
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);
      canvas.drawCircle(pos, GameConfig.playerRadius * 3.5, innerPaint);
    }
  }

  // ── Anillo de pulso que se expande con combo ──
  void _paintPulseRing(Canvas canvas, Offset pos, double comboIntensity) {
    if (comboIntensity < 0.1) return;

    // Anillo que pulsa
    final ringPhase = (_pulseTime * 1.5) % 1.0;
    final ringRadius =
        GameConfig.playerRadius * 2 +
        ringPhase * GameConfig.playerRadius * 4 * comboIntensity;
    final ringAlpha = (1.0 - ringPhase) * 0.25 * comboIntensity;

    final ringPaint =
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.0
          ..color = Color.fromRGBO(180, 220, 255, ringAlpha);

    canvas.drawCircle(pos, ringRadius, ringPaint);
  }

  // ── Punto central con brillo dinámico ──
  void _paintCore(Canvas canvas, Offset pos, double comboIntensity) {
    // Brillo del core pulsa suavemente
    final brightness = 0.9 + sin(_pulseTime * 4.0) * 0.1;
    final coreColor = Color.fromRGBO(255, (255 * brightness).round(), 255, 1.0);

    final corePaint =
        Paint()
          ..color = coreColor
          ..maskFilter =
              comboIntensity > 0.3
                  ? const MaskFilter.blur(BlurStyle.solid, 1)
                  : null;

    canvas.drawCircle(pos, GameConfig.playerRadius, corePaint);

    // Highlight especular diminuto
    final highlightPaint =
        Paint()..color = const Color.fromRGBO(255, 255, 255, 0.7);
    canvas.drawCircle(
      pos + const Offset(-1.5, -1.5),
      GameConfig.playerRadius * 0.3,
      highlightPaint,
    );
  }
}
