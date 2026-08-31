import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../../features/auth/data/repositories/user_prefs_repository.dart';
import 'ad_config.dart';

/// Precarga un intersticial y lo muestra cada [AdConfig.kInterstitialFrequency]
/// partidas terminadas. Best-effort: si el ad no llegó a cargar a tiempo, no
/// bloquea la navegación ni reintenta mostrarlo después.
class InterstitialAdController {
  InterstitialAdController({required UserPrefsRepository userPrefsRepository})
      : _userPrefsRepository = userPrefsRepository;

  final UserPrefsRepository _userPrefsRepository;
  InterstitialAd? _ad;

  void load() {
    InterstitialAd.load(
      adUnitId: AdConfig.interstitialAdUnitId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) => _ad = ad,
        onAdFailedToLoad: (_) => _ad = null,
      ),
    );
  }

  Future<void> showIfDue() async {
    final count = await _userPrefsRepository.incrementMatchesPlayedCount();
    if (count % AdConfig.kInterstitialFrequency != 0) return;

    final ad = _ad;
    if (ad == null) return;
    _ad = null;

    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        load();
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        ad.dispose();
        load();
      },
    );
    await ad.show();
  }

  void dispose() {
    _ad?.dispose();
    _ad = null;
  }
}
