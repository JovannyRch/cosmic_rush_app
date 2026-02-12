import 'package:flutter/material.dart';

import 'package:cosmic_rush/l10n/generated/app_localizations.dart';

import 'package:cosmic_rush/game/models/game_state.dart';

/// HUD superpuesto al canvas del juego.
///
/// Muestra score, combo, tiempo y pantallas de inicio/fin
/// con animaciones sutiles y transiciones elegantes.
class GameHud extends StatefulWidget {
  const GameHud({
    super.key,
    required this.phase,
    required this.score,
    required this.combo,
    required this.maxCombo,
    required this.multiplier,
    required this.comboIntensity,
    required this.velocity,
    required this.distance,
    required this.timeRemaining,
    required this.timeRemainingRatio,
    required this.countdownValue,
    required this.mode,
    required this.onModeSelected,
    this.isAdReady = false,
    this.isAdLoading = false,
    this.scoreMultiplied = false,
    this.onMultiplyScore,
    this.onInitialBoost,
    this.showComboRecovery = false,
    this.onRecoverCombo,
  });

  final GamePhase phase;
  final double score;
  final int combo;
  final int maxCombo;
  final double multiplier;
  final double comboIntensity;
  final double velocity;
  final double distance;
  final String timeRemaining;
  final double timeRemainingRatio;
  final int countdownValue;
  final GameMode mode;
  final void Function(GameMode) onModeSelected;

  // ── Ad state ────────────────────────────────────────────
  final bool isAdReady;
  final bool isAdLoading;
  final bool scoreMultiplied;
  final VoidCallback? onMultiplyScore;
  final VoidCallback? onInitialBoost;
  final bool showComboRecovery;
  final VoidCallback? onRecoverCombo;

  @override
  State<GameHud> createState() => _GameHudState();
}

class _GameHudState extends State<GameHud> with TickerProviderStateMixin {
  // ── Estilos ─────────────────────────────────────────────
  static const _fontFamily = 'Inter';

  static const _scoreStyle = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 42,
    fontWeight: FontWeight.w700,
    color: Colors.white,
    letterSpacing: 2,
    height: 1,
  );

  static const _labelStyle = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 11,
    fontWeight: FontWeight.w400,
    color: Colors.white38,
    letterSpacing: 4,
  );

  static const _comboStyle = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: Colors.white70,
    letterSpacing: 1,
  );

  static const _countdownStyle = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 72,
    fontWeight: FontWeight.w200,
    color: Colors.white,
    letterSpacing: 4,
  );

  // ── Animaciones ─────────────────────────────────────────
  late AnimationController _phaseController;
  late AnimationController _countdownController;
  late Animation<double> _fadeIn;

  @override
  void initState() {
    super.initState();
    _phaseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _countdownController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _fadeIn = CurvedAnimation(
      parent: _phaseController,
      curve: Curves.easeOutCubic,
    );
    _phaseController.forward();
  }

  @override
  void didUpdateWidget(GameHud oldWidget) {
    super.didUpdateWidget(oldWidget);

    // Transición entre fases
    if (widget.phase != oldWidget.phase) {
      _phaseController.reset();
      _phaseController.forward();
    }

    // Animación de countdown
    if (widget.countdownValue != oldWidget.countdownValue &&
        widget.phase == GamePhase.countdown) {
      _countdownController.reset();
      _countdownController.forward();
    }
  }

  @override
  void dispose() {
    _phaseController.dispose();
    _countdownController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = S.of(context);
    return SafeArea(
      child: AnimatedBuilder(
        animation: _fadeIn,
        builder: (context, child) {
          return Opacity(
            opacity: _fadeIn.value.clamp(0.0, 1.0),
            child: switch (widget.phase) {
              GamePhase.idle => _buildIdleScreen(l),
              GamePhase.countdown => _buildCountdown(),
              GamePhase.playing => _buildPlayingHud(l),
              GamePhase.finished => _buildFinishedScreen(l),
            },
          );
        },
      ),
    );
  }

  // ── Pantalla de inicio ─────────────────────────────────
  Widget _buildIdleScreen(S l) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Título con gradiente sutil
          ShaderMask(
            shaderCallback: (bounds) {
              return const LinearGradient(
                colors: [Colors.white, Color(0xFFAABBDD), Colors.white],
                stops: [0.0, 0.5, 1.0],
              ).createShader(bounds);
            },
            child: Text(
              l.appTitle.toUpperCase(),
              style: const TextStyle(
                fontFamily: _fontFamily,
                fontSize: 28,
                fontWeight: FontWeight.w300,
                color: Colors.white,
                letterSpacing: 8,
              ),
            ),
          ),
          const SizedBox(height: 6),
          // Línea decorativa bajo el título
          Container(
            width: 60,
            height: 1,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.transparent,
                  Colors.white.withAlpha(30),
                  Colors.transparent,
                ],
              ),
            ),
          ),
          const SizedBox(height: 48),
          ...GameMode.values.map((m) => _buildModeButton(m, l)),
          // Ad: Initial Boost
          if (widget.isAdReady || widget.isAdLoading) ...[
            const SizedBox(height: 24),
            _RewardAdButton(
              label: l.adsInitialBoost,
              icon: Icons.rocket_launch_rounded,
              isLoading: widget.isAdLoading,
              isReady: widget.isAdReady,
              onTap: widget.onInitialBoost,
            ),
          ],
          const SizedBox(height: 48),
          _PulsingText(
            text: l.tapToStart,
            style: _labelStyle.copyWith(fontSize: 13, color: Colors.white24),
          ),
        ],
      ),
    );
  }

  Widget _buildModeButton(GameMode m, S l) {
    final isSelected = widget.mode == m;
    final label = switch (m) {
      GameMode.oneMinute => l.modeOneMinute,
      GameMode.threeMinutes => l.modeThreeMinutes,
      GameMode.infinite => l.modeInfinite,
    };
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) {}, // Absorber para no disparar inicio de partida
        onTap: () => widget.onModeSelected(m),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
          width: 200,
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            border: Border.all(
              color: isSelected ? Colors.white24 : Colors.white10,
              width: isSelected ? 1.5 : 1.0,
            ),
            borderRadius: BorderRadius.circular(8),
            color: isSelected ? Colors.white.withAlpha(5) : Colors.transparent,
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              fontFamily: _fontFamily,
              fontSize: 16,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
              color: isSelected ? Colors.white70 : Colors.white38,
              letterSpacing: 4,
            ),
          ),
        ),
      ),
    );
  }

  // ── Countdown con escala ──────────────────────────────
  Widget _buildCountdown() {
    return Center(
      child: AnimatedBuilder(
        animation: _countdownController,
        builder: (context, child) {
          final scale =
              1.0 +
              (1.0 -
                      Curves.easeOutCubic.transform(
                        _countdownController.value,
                      )) *
                  0.3;
          final opacity = Curves.easeIn.transform(
            (_countdownController.value < 0.8)
                ? 1.0
                : (1.0 - (_countdownController.value - 0.8) / 0.2),
          );

          return Transform.scale(
            scale: scale,
            child: Opacity(
              opacity: opacity.clamp(0.0, 1.0),
              child: Text('${widget.countdownValue}', style: _countdownStyle),
            ),
          );
        },
      ),
    );
  }

  // ── HUD durante juego ─────────────────────────────────
  Widget _buildPlayingHud(S l) {
    return Stack(
      children: [
        // Score arriba centro
        Positioned(
          top: 16,
          left: 0,
          right: 0,
          child: Column(
            children: [
              Text(l.score, style: _labelStyle),
              const SizedBox(height: 4),
              _AnimatedScore(score: widget.score),
              if (widget.timeRemaining.isNotEmpty) ...[
                const SizedBox(height: 8),
                _TimerDisplay(
                  timeRemaining: widget.timeRemaining,
                  timeRatio: widget.timeRemainingRatio,
                ),
              ],
            ],
          ),
        ),

        // Distancia arriba izquierda
        Positioned(
          top: 20,
          left: 20,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l.distance, style: _labelStyle),
              Text(
                l.distanceValue(widget.distance.toInt()),
                style: _comboStyle.copyWith(fontSize: 14),
              ),
            ],
          ),
        ),

        // Multiplicador arriba derecha
        Positioned(
          top: 20,
          right: 20,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(l.multiplier, style: _labelStyle),
              _AnimatedMultiplier(multiplier: widget.multiplier, l: l),
            ],
          ),
        ),

        // Barra de combo abajo
        Positioned(
          bottom: 40,
          left: 32,
          right: 32,
          child: Column(
            children: [
              if (widget.combo > 0)
                _ComboLabel(
                  combo: widget.combo,
                  intensity: widget.comboIntensity,
                  l: l,
                ),
              const SizedBox(height: 8),
              _ComboBar(intensity: widget.comboIntensity),
            ],
          ),
        ),

        // Combo recovery ad button (aparece brevemente al perder combo)
        if (widget.showComboRecovery)
          Positioned(
            bottom: 90,
            left: 0,
            right: 0,
            child: Center(
              child: _RewardAdButton(
                label: l.adsRecoverCombo,
                icon: Icons.replay_rounded,
                isLoading: false,
                isReady: true,
                onTap: widget.onRecoverCombo,
              ),
            ),
          ),
      ],
    );
  }

  // ── Pantalla de fin ────────────────────────────────────
  Widget _buildFinishedScreen(S l) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(l.runComplete, style: _labelStyle.copyWith(letterSpacing: 6)),
          const SizedBox(height: 20),
          // Score grande con gradiente
          ShaderMask(
            shaderCallback: (bounds) {
              return const LinearGradient(
                colors: [Colors.white, Color(0xFFCCDDFF)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ).createShader(bounds);
            },
            child: Text(
              widget.score.toInt().toString(),
              style: _scoreStyle.copyWith(fontSize: 56),
            ),
          ),
          if (widget.scoreMultiplied)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                l.adsScoreDoubled,
                style: _labelStyle.copyWith(
                  color: Colors.cyanAccent.withAlpha(180),
                  letterSpacing: 2,
                ),
              ),
            ),
          const SizedBox(height: 16),
          // Stats en fila
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _StatChip(
                label: l.bestCombo(widget.maxCombo),
                icon: Icons.bolt_rounded,
              ),
              const SizedBox(width: 16),
              _StatChip(
                label: l.distanceStat(widget.distance.toInt()),
                icon: Icons.straighten_rounded,
              ),
            ],
          ),
          // Ad: Multiply Score x2
          if (!widget.scoreMultiplied &&
              (widget.isAdReady || widget.isAdLoading)) ...[
            const SizedBox(height: 28),
            _RewardAdButton(
              label: l.adsMultiplyScore,
              icon: Icons.play_circle_outline_rounded,
              isLoading: widget.isAdLoading,
              isReady: widget.isAdReady,
              onTap: widget.onMultiplyScore,
            ),
          ],
          const SizedBox(height: 48),
          _PulsingText(
            text: l.tapToPlayAgain,
            style: _labelStyle.copyWith(fontSize: 13, color: Colors.white24),
          ),
        ],
      ),
    );
  }
}

// ═════════════════════════════════════════════════════════
// Sub-widgets con animaciones
// ═════════════════════════════════════════════════════════

/// Texto que pulsa suavemente para indicar acción requerida.
class _PulsingText extends StatefulWidget {
  const _PulsingText({required this.text, required this.style});

  final String text;
  final TextStyle style;

  @override
  State<_PulsingText> createState() => _PulsingTextState();
}

class _PulsingTextState extends State<_PulsingText>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Opacity(
          opacity: 0.4 + _controller.value * 0.6,
          child: Text(widget.text, style: widget.style),
        );
      },
    );
  }
}

/// Score animado con interpolación suave.
class _AnimatedScore extends StatelessWidget {
  const _AnimatedScore({required this.score});

  final double score;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(end: score),
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOut,
      builder: (context, value, child) {
        return Text(
          value.toInt().toString(),
          style: const TextStyle(
            fontFamily: 'Inter',
            fontSize: 42,
            fontWeight: FontWeight.w700,
            color: Colors.white,
            letterSpacing: 2,
            height: 1,
          ),
        );
      },
    );
  }
}

/// Multiplicador con color dinámico.
class _AnimatedMultiplier extends StatelessWidget {
  const _AnimatedMultiplier({required this.multiplier, required this.l});

  final double multiplier;
  final S l;

  @override
  Widget build(BuildContext context) {
    final t = ((multiplier - 1.0) / 4.0).clamp(0.0, 1.0);
    final color = Color.lerp(Colors.white54, Colors.cyanAccent, t)!;
    return TweenAnimationBuilder<double>(
      tween: Tween(end: multiplier),
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
      builder: (context, value, child) {
        return Text(
          l.multiplierValue(value.toStringAsFixed(1)),
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: color,
            letterSpacing: 1,
          ),
        );
      },
    );
  }
}

/// Display de tiempo con color de urgencia.
class _TimerDisplay extends StatelessWidget {
  const _TimerDisplay({required this.timeRemaining, required this.timeRatio});

  final String timeRemaining;
  final double timeRatio;

  @override
  Widget build(BuildContext context) {
    final isUrgent = timeRatio < 0.2;
    return AnimatedDefaultTextStyle(
      duration: const Duration(milliseconds: 400),
      style: TextStyle(
        fontFamily: 'Inter',
        fontSize: isUrgent ? 16 : 14,
        fontWeight: isUrgent ? FontWeight.w600 : FontWeight.w400,
        color: isUrgent ? Colors.redAccent.withAlpha(180) : Colors.white30,
        letterSpacing: 4,
      ),
      child: Text(timeRemaining),
    );
  }
}

/// Label de combo con efecto de escala.
class _ComboLabel extends StatelessWidget {
  const _ComboLabel({
    required this.combo,
    required this.intensity,
    required this.l,
  });

  final int combo;
  final double intensity;
  final S l;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(end: 1.0),
      duration: const Duration(milliseconds: 150),
      curve: Curves.easeOut,
      builder: (context, value, child) {
        return Transform.scale(
          scale: 0.8 + value * 0.2,
          child: Opacity(
            opacity: value,
            child: Text(
              l.combo(combo),
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Color.lerp(Colors.white54, Colors.cyanAccent, intensity),
                letterSpacing: 1,
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Chip de estadística para pantalla de fin.
class _StatChip extends StatelessWidget {
  const _StatChip({required this.label, required this.icon});

  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.white10),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: Colors.white24),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: Colors.white38,
              letterSpacing: 1,
            ),
          ),
        ],
      ),
    );
  }
}

/// Botón de recompensa por anuncio, estilo consistente con el UI minimalista.
class _RewardAdButton extends StatelessWidget {
  const _RewardAdButton({
    required this.label,
    required this.icon,
    required this.isLoading,
    required this.isReady,
    this.onTap,
  });

  final String label;
  final IconData icon;
  final bool isLoading;
  final bool isReady;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) {}, // Absorber tap para que no llegue al juego
      onTap: isReady ? onTap : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: BoxDecoration(
          border: Border.all(
            color: isReady ? Colors.cyanAccent.withAlpha(60) : Colors.white10,
          ),
          borderRadius: BorderRadius.circular(8),
          color: isReady ? Colors.cyanAccent.withAlpha(8) : Colors.transparent,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isLoading)
              const SizedBox(
                width: 14,
                height: 14,
                child: CircularProgressIndicator(
                  strokeWidth: 1.5,
                  color: Colors.white24,
                ),
              )
            else
              Icon(
                icon,
                size: 16,
                color:
                    isReady ? Colors.cyanAccent.withAlpha(180) : Colors.white24,
              ),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color:
                    isReady ? Colors.cyanAccent.withAlpha(200) : Colors.white24,
                letterSpacing: 2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Barra horizontal que indica la intensidad del combo con gradiente animado.
class _ComboBar extends StatelessWidget {
  const _ComboBar({required this.intensity});
  final double intensity;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 3,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(2),
        color: Colors.white.withAlpha(8),
      ),
      alignment: Alignment.centerLeft,
      child: AnimatedFractionallySizedBox(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
        widthFactor: intensity.clamp(0.0, 1.0),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(2),
            gradient: LinearGradient(
              colors: [
                Colors.white.withAlpha(20),
                Color.lerp(Colors.cyanAccent, Colors.purpleAccent, intensity) ??
                    Colors.cyanAccent,
              ],
            ),
            boxShadow:
                intensity > 0.5
                    ? [
                      BoxShadow(
                        color: Colors.cyanAccent.withAlpha(
                          (intensity * 40).round(),
                        ),
                        blurRadius: 6,
                        spreadRadius: 0,
                      ),
                    ]
                    : null,
          ),
        ),
      ),
    );
  }
}
