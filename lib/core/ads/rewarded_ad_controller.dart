import 'dart:async';

import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'ad_config.dart';

/// Precarga un anuncio recompensado y lo muestra a pedido del usuario.
///
/// A diferencia del intersticial (que se dispara solo entre partidas), este
/// solo se muestra cuando el usuario toca el botón de "ver anuncio por
/// monedas". [show] devuelve `true` únicamente si el usuario completó el
/// anuncio y AdMob disparó la recompensa.
class RewardedAdController {
  RewardedAd? _ad;

  bool get isReady => _ad != null;

  void load() {
    RewardedAd.load(
      adUnitId: AdConfig.rewardedAdUnitId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) => _ad = ad,
        onAdFailedToLoad: (_) => _ad = null,
      ),
    );
  }

  /// Muestra el anuncio si está listo y espera a que se cierre. Devuelve
  /// `true` si el usuario ganó la recompensa (vio el anuncio completo).
  ///
  /// `ad.show()` resuelve apenas se invoca en la plataforma, no al cerrarse el
  /// anuncio, así que el resultado se espera con un [Completer] que se
  /// resuelve en los callbacks de cierre/fallo.
  Future<bool> show() async {
    final ad = _ad;
    if (ad == null) return false;
    _ad = null;

    var earned = false;
    final closed = Completer<bool>();

    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        load();
        if (!closed.isCompleted) closed.complete(earned);
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        ad.dispose();
        load();
        if (!closed.isCompleted) closed.complete(false);
      },
    );

    // El monto real de la recompensa lo decide la app
    // (`AdConfig.kRewardedAdCoins`), no el `RewardItem` de AdMob.
    await ad.show(onUserEarnedReward: (_, _) => earned = true);
    return closed.future;
  }

  void dispose() {
    _ad?.dispose();
    _ad = null;
  }
}
