import 'flavor.dart';

/// Which AdMob app and ad units the app uses. These are not secret: every
/// installed app shows them. The Gradle build reads [storeApp] from here too.
///
/// The dev app always shows Google's test ads. Showing or tapping our own
/// real ads would get the AdMob account closed.
abstract final class AdIds {
  // The three to change, from the AdMob website: see store/ads.md.
  static const storeApp = 'ca-app-pub-3940256099942544~3347511713';
  static const storeBanner = 'ca-app-pub-3940256099942544/9214589741';
  static const storeRewarded = 'ca-app-pub-3940256099942544/5224354917';

  static const _testBanner = 'ca-app-pub-3940256099942544/9214589741';
  static const _testRewarded = 'ca-app-pub-3940256099942544/5224354917';

  static const banner = includesDevTools ? _testBanner : storeBanner;
  static const rewarded = includesDevTools ? _testRewarded : storeRewarded;

  /// Google's own publisher number, for test ads.
  static const _google = 'ca-app-pub-3940256099942544';

  /// False until the three real ids are in. The store app then has no ads,
  /// asks for no consent and limits nobody.
  static bool get storeIsSetUp => ![
    storeApp,
    storeBanner,
    storeRewarded,
  ].any((id) => id.startsWith(_google));

  static bool get inUse => includesDevTools || storeIsSetUp;
}
