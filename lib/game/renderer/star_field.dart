import 'dart:math';
import 'dart:ui';

import 'package:cosmic_rush/game/models/game_config.dart';

/// Representa una estrella individual en el campo estelar.
class _Star {
  double x;
  double y;
  double size;
  double speed; // multiplicador de velocidad (parallax)
  double opacity;

  /// Capa de profundidad: 0 = lejana, 1 = media, 2 = cercana.
  int layer;

  /// Twinkle phase para parpadeo sutil.
  double twinklePhase;

  _Star({
    required this.x,
    required this.y,
    required this.size,
    required this.speed,
    required this.opacity,
    required this.layer,
    required this.twinklePhase,
  });
}

/// Campo de estrellas con parallax de 3 capas y progresión cósmica.
///
/// Separado del painter principal para mantener responsabilidad única.
class StarField {
  StarField();

  final List<_Star> _stars = [];
  final Random _rng = Random();
  bool _initialized = false;

  /// Acumulador para el twinkle animation.
  double _twinkleTime = 0;

  /// Inicializa las estrellas para el tamaño de pantalla dado.
  void initialize(Size screenSize) {
    if (_initialized) return;
    _stars.clear();
    for (int i = 0; i < GameConfig.starCount; i++) {
      _stars.add(_createStar(screenSize, randomY: true));
    }
    _initialized = true;
  }

  /// Actualiza posiciones. [velocity] es la velocidad actual del jugador.
  /// [distanceNormalized] (0-1) controla la progresión cósmica visual.
  void update(
    double dt,
    double velocity,
    Size screenSize, {
    double distanceNormalized = 0,
  }) {
    _twinkleTime += dt;

    final baseScroll = GameConfig.starBaseSpeed + velocity * 0.5;

    for (final star in _stars) {
      // Capas cercanas se mueven más rápido (parallax)
      final layerMultiplier = 0.4 + star.layer * 0.4;
      star.y += baseScroll * star.speed * layerMultiplier * dt;

      // Reciclar estrella que sale de pantalla
      if (star.y > screenSize.height + 10) {
        star.y = -10;
        star.x = _rng.nextDouble() * screenSize.width;
        _assignStarProperties(star, distanceNormalized);
      }
    }
  }

  /// Dibuja las estrellas en el canvas con progresión cósmica.
  void paint(Canvas canvas, Size size, {double distanceNormalized = 0}) {
    final paint = Paint();

    // Tinte de color según progresión cósmica
    final cosmicTint = _getCosmicTint(distanceNormalized);

    for (final star in _stars) {
      // Twinkle sutil
      final twinkle =
          (sin((_twinkleTime * 2.0 + star.twinklePhase) * pi) * 0.15 + 0.85)
              .clamp(0.0, 1.0);
      final alpha = (star.opacity * twinkle).clamp(0.0, 1.0);

      // Color base blanco con tinte cósmico sutil
      final r = _lerpDouble(255, cosmicTint.r * 255, 0.2).round();
      final g = _lerpDouble(255, cosmicTint.g * 255, 0.15).round();
      final b = _lerpDouble(255, cosmicTint.b * 255, 0.2).round();

      paint.color = Color.fromRGBO(r, g, b, alpha);

      // Estrellas grandes en capa cercana tienen un glow sutil
      if (star.layer == 2 && star.size > 1.8) {
        final glowPaint =
            Paint()
              ..color = Color.fromRGBO(r, g, b, alpha * 0.2)
              ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);
        canvas.drawCircle(Offset(star.x, star.y), star.size * 2.5, glowPaint);
      }

      canvas.drawCircle(Offset(star.x, star.y), star.size, paint);
    }
  }

  /// Reinicia el campo estelar.
  void reset() {
    _initialized = false;
    _stars.clear();
    _twinkleTime = 0;
  }

  // ── Helpers ─────────────────────────────────────────────

  _Star _createStar(Size screenSize, {bool randomY = false}) {
    final layer = _rng.nextInt(3); // 0, 1, 2
    return _Star(
      x: _rng.nextDouble() * screenSize.width,
      y:
          randomY
              ? _rng.nextDouble() * screenSize.height
              : -_rng.nextDouble() * 50,
      size: _sizeForLayer(layer),
      speed: _rng.nextDouble() * 0.8 + 0.2,
      opacity: _opacityForLayer(layer),
      layer: layer,
      twinklePhase: _rng.nextDouble() * 2.0,
    );
  }

  void _assignStarProperties(_Star star, double distanceNormalized) {
    star.layer = _rng.nextInt(3);
    star.size = _sizeForLayer(star.layer);
    star.speed = _rng.nextDouble() * 0.8 + 0.2;
    star.opacity = _opacityForLayer(star.layer);
    star.twinklePhase = _rng.nextDouble() * 2.0;

    // Mayor densidad/brillo a distancias altas
    if (distanceNormalized > 0.3) {
      star.opacity *= 1.0 + distanceNormalized * 0.4;
      star.opacity = star.opacity.clamp(0.0, 0.95);
    }
  }

  double _sizeForLayer(int layer) {
    return switch (layer) {
      0 => _rng.nextDouble() * 0.8 + 0.3, // lejanas: pequeñas
      1 => _rng.nextDouble() * 1.2 + 0.6, // medias
      _ => _rng.nextDouble() * 2.0 + 0.8, // cercanas: grandes
    };
  }

  double _opacityForLayer(int layer) {
    return switch (layer) {
      0 => _rng.nextDouble() * 0.25 + 0.1, // lejanas: tenues
      1 => _rng.nextDouble() * 0.4 + 0.2,
      _ => _rng.nextDouble() * 0.6 + 0.3, // cercanas: brillantes
    };
  }

  /// Tinte cósmico que evoluciona con la distancia.
  Color _getCosmicTint(double t) {
    // 0.0: blanco neutro → 0.5: azul cian → 1.0: violeta suave
    if (t < 0.5) {
      final p = t / 0.5;
      return Color.fromRGBO(
        _lerpDouble(255, 180, p).round(),
        _lerpDouble(255, 220, p).round(),
        255,
        1.0,
      );
    } else {
      final p = (t - 0.5) / 0.5;
      return Color.fromRGBO(
        _lerpDouble(180, 200, p).round(),
        _lerpDouble(220, 180, p).round(),
        _lerpDouble(255, 240, p).round(),
        1.0,
      );
    }
  }

  static double _lerpDouble(double a, double b, double t) => a + (b - a) * t;
}
