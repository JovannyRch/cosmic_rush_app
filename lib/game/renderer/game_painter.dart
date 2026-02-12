import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'package:cosmic_rush/game/engine/game_engine.dart';
import 'package:cosmic_rush/game/renderer/player_renderer.dart';
import 'package:cosmic_rush/game/renderer/star_field.dart';

/// CustomPainter principal que compone todos los sub-renderers.
///
/// Se repinta cada frame gracias al [Listenable] del ticker.
/// Incluye fondo dinámico con progresión cósmica y nebulosas sutiles.
class GamePainter extends CustomPainter {
  GamePainter({
    required this.engine,
    required this.starField,
    required this.playerRenderer,
    required Listenable repaint,
  }) : super(repaint: repaint);

  final GameEngine engine;
  final StarField starField;
  final PlayerRenderer playerRenderer;

  /// Distancia normalizada para progresión visual (0-1).
  /// Se estabiliza en 1.0 a 50,000 de distancia.
  double get _distanceNormalized => (engine.distance / 50000.0).clamp(0.0, 1.0);

  @override
  void paint(Canvas canvas, Size size) {
    _paintBackground(canvas, size);
    _paintNebula(canvas, size);
    starField.paint(canvas, size, distanceNormalized: _distanceNormalized);
    playerRenderer.paint(
      canvas,
      size,
      comboIntensity: engine.comboIntensity,
      velocityNormalized: engine.velocityNormalized,
    );
  }

  void _paintBackground(Canvas canvas, Size size) {
    final rect = Rect.fromLTWH(0, 0, size.width, size.height);
    final t = _distanceNormalized;

    // Colores que evolucionan con la distancia
    final topColor =
        Color.lerp(const Color(0xFF000000), const Color(0xFF030810), t)!;
    final midColor =
        Color.lerp(const Color(0xFF060F1A), const Color(0xFF0A0F20), t)!;
    final bottomColor =
        Color.lerp(const Color(0xFF0B1C2D), const Color(0xFF0D1228), t)!;

    final gradient = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [topColor, midColor, bottomColor],
      stops: const [0.0, 0.5, 1.0],
    );
    final paint = Paint()..shader = gradient.createShader(rect);
    canvas.drawRect(rect, paint);
  }

  /// Pinta nebulosas sutiles que aparecen con la distancia.
  void _paintNebula(Canvas canvas, Size size) {
    final t = _distanceNormalized;
    if (t < 0.15) return; // No nebulosas al inicio

    final nebulaAlpha = ((t - 0.15) * 0.12).clamp(0.0, 0.06);

    // Nebulosa superior derecha (tono azul-violeta)
    _paintNebulaBlob(
      canvas,
      Offset(size.width * 0.75, size.height * 0.2),
      size.width * 0.5,
      Color.fromRGBO(80, 60, 160, nebulaAlpha),
    );

    // Nebulosa inferior izquierda (tono cian)
    if (t > 0.35) {
      _paintNebulaBlob(
        canvas,
        Offset(size.width * 0.2, size.height * 0.7),
        size.width * 0.4,
        Color.fromRGBO(40, 100, 140, nebulaAlpha * 0.7),
      );
    }

    // Nebulosa central sutil (tono rosado, distancias altas)
    if (t > 0.6) {
      _paintNebulaBlob(
        canvas,
        Offset(size.width * 0.5, size.height * 0.45),
        size.width * 0.35,
        Color.fromRGBO(120, 60, 100, nebulaAlpha * 0.5),
      );
    }
  }

  void _paintNebulaBlob(
    Canvas canvas,
    Offset center,
    double radius,
    Color color,
  ) {
    final paint =
        Paint()
          ..shader = ui.Gradient.radial(
            center,
            radius,
            [color, color.withAlpha(0)],
            [0.0, 1.0],
          )
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 40);
    canvas.drawCircle(center, radius, paint);
  }

  @override
  bool shouldRepaint(covariant GamePainter oldDelegate) => true;
}
