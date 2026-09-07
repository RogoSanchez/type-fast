import 'dart:io';

/// IDs de **PRODUCCIÓN** AdMob (Android) + TEST oficiales en iOS.
/// Android usa cuenta real 7645451131476026; iOS sigue con TEST de Google.
class AdConfig {
  const AdConfig._();

  static String get bannerAdUnitId => Platform.isIOS
      ? 'ca-app-pub-3940256099942544/2934735716'
      : 'ca-app-pub-7645451131476026/2041596510';

  static String get interstitialAdUnitId => Platform.isIOS
      ? 'ca-app-pub-3940256099942544/4411468910'
      : 'ca-app-pub-7645451131476026/1790315074';

  static String get rewardedAdUnitId => Platform.isIOS
      ? 'ca-app-pub-3940256099942544/1712485313'
      : 'ca-app-pub-7645451131476026/1403302268';
  //Pruebas
  // static String get bannerAdUnitId => Platform.isIOS
  //     ? 'ca-app-pub-3940256099942544/2934735716'
  //     : 'ca-app-pub-3940256099942544/6300978111';

  // static String get interstitialAdUnitId => Platform.isIOS
  //     ? 'ca-app-pub-3940256099942544/4411468910'
  //     : 'ca-app-pub-3940256099942544/1033173712';

  // static String get rewardedAdUnitId => Platform.isIOS
  //     ? 'ca-app-pub-3940256099942544/1712485313'
  //     : 'ca-app-pub-3940256099942544/5224354917';

  /// Monedas que otorga completar un anuncio recompensado. El monto lo decide
  /// la app, no el `RewardItem` que reporte AdMob.
  static const int kRewardedAdCoins = 200;

  /// Monedas que otorga ganar una partida real (online o LAN).
  static const int kWinCoins = 20;

  /// Cada cuántas partidas terminadas se intenta mostrar un intersticial.
  static const int kInterstitialFrequency = 3;
}
