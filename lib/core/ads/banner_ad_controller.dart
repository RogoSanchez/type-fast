import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'ad_config.dart';

sealed class BannerAdState {
  const BannerAdState();
}

class BannerAdLoading extends BannerAdState {
  const BannerAdLoading();
}

class BannerAdLoaded extends BannerAdState {
  const BannerAdLoaded(this.ad);
  final BannerAd ad;
}

class BannerAdFailed extends BannerAdState {
  const BannerAdFailed();
}

/// Carga y libera el banner ad mostrado en el `AppShell`.
class BannerAdController extends StateNotifier<BannerAdState> {
  BannerAdController() : super(const BannerAdLoading());

  void load() {
    final ad = BannerAd(
      adUnitId: AdConfig.bannerAdUnitId,
      size: AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (ad) {
          if (mounted) state = BannerAdLoaded(ad as BannerAd);
        },
        onAdFailedToLoad: (ad, error) {
          ad.dispose();
          if (mounted) state = const BannerAdFailed();
        },
      ),
    );
    ad.load();
  }

  @override
  void dispose() {
    final current = state;
    if (current is BannerAdLoaded) {
      current.ad.dispose();
    }
    super.dispose();
  }
}
