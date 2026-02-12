import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import 'package:cosmic_rush/game/engine/game_engine.dart';
import 'package:cosmic_rush/game/models/game_state.dart';
import 'package:cosmic_rush/game/renderer/game_painter.dart';
import 'package:cosmic_rush/game/renderer/player_renderer.dart';
import 'package:cosmic_rush/game/renderer/star_field.dart';
import 'package:cosmic_rush/game/widgets/game_hud.dart';
import 'package:cosmic_rush/services/rewarded_ad_service.dart';
import 'package:cosmic_rush/services/score_submission_service.dart';

/// Widget principal del juego.
///
/// Maneja el game loop con [Ticker] a 60fps y compone
/// el CustomPainter con el HUD overlay.
class GameWidget extends StatefulWidget {
  const GameWidget({super.key});

  @override
  State<GameWidget> createState() => _GameWidgetState();
}

class _GameWidgetState extends State<GameWidget>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  late final GameEngine _engine;
  late final StarField _starField;
  late final PlayerRenderer _playerRenderer;

  final _repaintNotifier = _TickNotifier();
  Duration _lastFrameTime = Duration.zero;

  /// Muestra el botón de recuperar combo (se oculta automáticamente).
  bool _showComboRecovery = false;
  Timer? _comboRecoveryTimer;

  @override
  void initState() {
    super.initState();
    _engine = GameEngine();
    _starField = StarField();
    _playerRenderer = PlayerRenderer();

    _engine.onGameOver = _handleGameOver;
    _engine.onComboLost = _handleComboLost;

    _ticker = createTicker(_onTick);
    _ticker.start();
  }

  @override
  void dispose() {
    _ticker.dispose();
    _comboRecoveryTimer?.cancel();
    super.dispose();
  }

  // ── Game Loop ──────────────────────────────────────────
  void _onTick(Duration elapsed) {
    if (_lastFrameTime == Duration.zero) {
      _lastFrameTime = elapsed;
      return;
    }

    final dt =
        (elapsed - _lastFrameTime).inMicroseconds /
        Duration.microsecondsPerSecond;
    _lastFrameTime = elapsed;

    final clampedDt = dt.clamp(0.0, 0.05);

    _engine.update(clampedDt);

    final size = MediaQuery.of(context).size;
    _starField.initialize(size);
    _starField.update(
      clampedDt,
      _engine.velocity,
      size,
      distanceNormalized: (_engine.distance / 50000.0).clamp(0.0, 1.0),
    );
    _playerRenderer.updateTrail(size, dt: clampedDt);

    _repaintNotifier.notify();
    setState(() {});
  }

  // ── Acciones del jugador ───────────────────────────────
  void _handleTap() {
    if (_engine.phase == GamePhase.idle ||
        _engine.phase == GamePhase.finished) {
      _startGame(_engine.mode);
      return;
    }
    _engine.onTap();
  }

  void _startGame(GameMode mode) {
    _engine.startGame(mode);
    _starField.reset();
    _playerRenderer.reset();
    _starField.initialize(MediaQuery.of(context).size);
  }

  void _handleGameOver() {
    setState(() {});

    ScoreSubmissionService.instance.submitRun(_engine).then((success) {
      if (success) {
        debugPrint('✅ Score submitted successfully');
      } else {
        debugPrint('❌ Score submission failed or invalid');
      }
    });
  }

  // ── Combo Recovery ─────────────────────────────────────
  void _handleComboLost() {
    if (!RewardedAdService.instance.isAdReady) return;

    setState(() => _showComboRecovery = true);

    // Auto-ocultar después de 4 segundos
    _comboRecoveryTimer?.cancel();
    _comboRecoveryTimer = Timer(const Duration(seconds: 4), () {
      if (mounted) setState(() => _showComboRecovery = false);
    });
  }

  void _handleRecoverCombo() {
    _comboRecoveryTimer?.cancel();
    setState(() => _showComboRecovery = false);

    final adService = RewardedAdService.instance;
    if (!adService.isAdReady) return;

    adService.showAd(
      rewardType: RewardType.recoverCombo,
      onReward: () {
        setState(() {
          _engine.recoverCombo();
        });
      },
    );
  }

  // ── Rewarded Ads ───────────────────────────────────────
  void _handleMultiplyScore() {
    final adService = RewardedAdService.instance;
    if (!adService.isAdReady) return;

    adService.showAd(
      rewardType: RewardType.multiplyScore,
      onReward: () {
        setState(() {
          _engine.multiplyScore();
        });
      },
    );
  }

  void _handleInitialBoost() {
    final adService = RewardedAdService.instance;
    if (!adService.isAdReady) return;

    adService.showAd(
      rewardType: RewardType.initialBoost,
      onReward: () {
        setState(() {
          _engine.applyInitialBoost();
        });
      },
    );
  }

  // ── Build ──────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _handleTap(),
      behavior: HitTestBehavior.opaque,
      child: Stack(
        children: [
          // Capa de renderizado
          RepaintBoundary(
            child: CustomPaint(
              painter: GamePainter(
                engine: _engine,
                starField: _starField,
                playerRenderer: _playerRenderer,
                repaint: _repaintNotifier,
              ),
              size: Size.infinite,
            ),
          ),

          // HUD overlay
          GameHud(
            phase: _engine.phase,
            score: _engine.score,
            combo: _engine.combo,
            maxCombo: _engine.maxCombo,
            multiplier: _engine.multiplier,
            comboIntensity: _engine.comboIntensity,
            velocity: _engine.velocity,
            distance: _engine.distance,
            timeRemaining: _engine.timeRemainingFormatted,
            timeRemainingRatio: _engine.timeRemainingRatio,
            countdownValue: _engine.countdownValue,
            mode: _engine.mode,
            onModeSelected: _startGame,
            isAdReady: RewardedAdService.instance.isAdReady,
            isAdLoading: RewardedAdService.instance.isLoading,
            scoreMultiplied: _engine.scoreMultiplied,
            onMultiplyScore: _handleMultiplyScore,
            onInitialBoost: _handleInitialBoost,
            showComboRecovery: _showComboRecovery,
            onRecoverCombo: _handleRecoverCombo,
          ),
        ],
      ),
    );
  }
}

/// Notificador ligero para disparar repaint del CustomPainter.
class _TickNotifier extends ChangeNotifier {
  void notify() => notifyListeners();
}
