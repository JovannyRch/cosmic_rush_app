import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

/// Tipo de recompensa que el jugador puede obtener.
enum RewardType {
  /// Duplicar el score final (x2).
  multiplyScore,

  /// Recuperar el combo perdido (durante partida).
  recoverCombo,

  /// Boost de velocidad inicial (pre-partida).
  initialBoost,
}

/// Servicio singleton para gestionar Rewarded Interstitial Ads de Google AdMob.
///
/// Usa [RewardedInterstitialAd] para una experiencia menos intrusiva.
/// Precarga un pool de anuncios, maneja estados de carga y errores,
/// y nunca interrumpe la experiencia del jugador.
class RewardedAdService extends ChangeNotifier {
  RewardedAdService._();
  static final RewardedAdService instance = RewardedAdService._();

  // ── Ad Unit IDs ─────────────────────────────────────────
  // IDs de prueba de Google. Reemplazar con IDs reales en producción.
  static String get _rewardedInterstitialAdUnitId {
    if (defaultTargetPlatform == TargetPlatform.android) {
      return 'ca-app-pub-3940256099942544/5354046379';
    } else if (defaultTargetPlatform == TargetPlatform.iOS) {
      return 'ca-app-pub-3940256099942544/6978759866';
    }
    return '';
  }

  // ── Estado ──────────────────────────────────────────────
  RewardedInterstitialAd? _ad;
  bool _isLoading = false;
  bool _isInitialized = false;
  int _retryAttempt = 0;
  static const int _maxRetries = 3;

  /// Si hay un anuncio listo para mostrar.
  bool get isAdReady => _ad != null;

  /// Si un anuncio se está cargando actualmente.
  bool get isLoading => _isLoading;

  /// Si la plataforma soporta ads.
  bool get isSupported =>
      defaultTargetPlatform == TargetPlatform.android ||
      defaultTargetPlatform == TargetPlatform.iOS;

  // ── Inicialización ─────────────────────────────────────
  /// Inicializa Mobile Ads SDK. Llamar una vez al inicio de la app.
  Future<void> initialize() async {
    if (_isInitialized || !isSupported) return;

    try {
      await MobileAds.instance.initialize();
      _isInitialized = true;
      debugPrint('📺 AdMob SDK initialized');
      // Precargar primer anuncio inmediatamente
      loadAd();
    } catch (e) {
      debugPrint('📺 AdMob init failed: $e');
    }
  }

  // ── Carga ──────────────────────────────────────────────
  /// Precarga un rewarded interstitial ad.
  ///
  /// Se llama automáticamente después de mostrar un anuncio
  /// y al inicializar el servicio.
  void loadAd() {
    if (!isSupported || !_isInitialized || _isLoading || _ad != null) return;

    _isLoading = true;
    notifyListeners();
    debugPrint('📺 Loading rewarded interstitial ad...');

    RewardedInterstitialAd.load(
      adUnitId: _rewardedInterstitialAdUnitId,
      request: const AdRequest(),
      rewardedInterstitialAdLoadCallback: RewardedInterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          debugPrint('📺 Rewarded interstitial ad loaded');
          _ad = ad;
          _isLoading = false;
          _retryAttempt = 0;
          notifyListeners();
        },
        onAdFailedToLoad: (error) {
          debugPrint('📺 Ad load failed (attempt $_retryAttempt): $error');
          _ad = null;
          _isLoading = false;
          notifyListeners();

          // Retry con backoff exponencial, máximo 3 intentos
          if (_retryAttempt < _maxRetries) {
            _retryAttempt++;
            final delay = Duration(seconds: 10 * _retryAttempt);
            debugPrint('📺 Retrying in ${delay.inSeconds}s...');
            Future.delayed(delay, loadAd);
          } else {
            debugPrint('📺 Max retries reached, ad unavailable');
          }
        },
      ),
    );
  }

  // ── Mostrar ────────────────────────────────────────────
  /// Muestra un rewarded interstitial ad.
  ///
  /// [onReward] se ejecuta cuando el usuario gana la recompensa.
  /// [onDismissed] se ejecuta cuando el anuncio se cierra (con o sin recompensa).
  ///
  /// Retorna `true` si la recompensa fue otorgada.
  Future<bool> showAd({
    required RewardType rewardType,
    required VoidCallback onReward,
    VoidCallback? onDismissed,
  }) async {
    if (_ad == null) {
      debugPrint('📺 No ad available for $rewardType');
      return false;
    }

    final ad = _ad!;
    _ad = null; // Consumir
    notifyListeners();

    final completer = Completer<bool>();
    bool rewarded = false;

    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdShowedFullScreenContent: (ad) {
        debugPrint('📺 Ad shown for $rewardType');
      },
      onAdDismissedFullScreenContent: (ad) {
        debugPrint('📺 Ad dismissed (rewarded: $rewarded)');
        ad.dispose();
        onDismissed?.call();
        // Precargar siguiente anuncio
        _retryAttempt = 0;
        loadAd();
        if (!completer.isCompleted) completer.complete(rewarded);
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        debugPrint('📺 Ad show failed: $error');
        ad.dispose();
        _retryAttempt = 0;
        loadAd();
        if (!completer.isCompleted) completer.complete(false);
      },
    );

    try {
      await ad.show(
        onUserEarnedReward: (_, reward) {
          debugPrint(
            '📺 Reward earned: ${reward.amount} ${reward.type} '
            'for $rewardType',
          );
          rewarded = true;
          onReward();
        },
      );
      return await completer.future;
    } catch (e) {
      debugPrint('📺 Error showing ad: $e');
      ad.dispose();
      loadAd();
      return false;
    }
  }

  // ── Cleanup ────────────────────────────────────────────
  void disposeAd() {
    _ad?.dispose();
    _ad = null;
    notifyListeners();
  }
}
