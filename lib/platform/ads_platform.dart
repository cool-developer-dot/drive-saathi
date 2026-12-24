import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../app/ad_ids.dart';
import '../app/flavor.dart';
import '../data/ads/ads_platform.dart';

// The only file that touches Google's ads. The ads library does not start
// with the app: only [start] starts it, and that only after consent.

class GoogleAds implements AdsPlatform {
  GoogleAds();

  /// Dev app only: pretend to be somewhere else, to see the consent form.
  /// `eea`, `us` or `other`, with --dart-define=ADS_TEST_PLACE=eea.
  static const _testPlace = includesDevTools
      ? String.fromEnvironment('ADS_TEST_PLACE')
      : '';

  /// Longer than this and the driver has moved on.
  static const _patience = Duration(seconds: 15);

  bool _started = false;

  @override
  Future<AdsConsent> askConsent() async {
    final updated = Completer<bool>();
    ConsentInformation.instance.requestConsentInfoUpdate(
      ConsentRequestParameters(
        consentDebugSettings: _testPlace == ''
            ? null
            : ConsentDebugSettings(
                debugGeography: switch (_testPlace) {
                  'eea' => DebugGeography.debugGeographyEea,
                  'us' => DebugGeography.debugGeographyRegulatedUsState,
                  _ => DebugGeography.debugGeographyOther,
                },
              ),
      ),
      () => updated.complete(true),
      (error) {
        debugPrint('DriveSaathi ads consent: ${error.errorCode}');
        updated.complete(false);
      },
    );
    // Without an answer from Google, the one from last time counts.
    if (await updated.future.timeout(_patience, onTimeout: () => false)) {
      await ConsentForm.loadAndShowConsentFormIfRequired((error) {
        if (error != null) {
          debugPrint('DriveSaathi ads consent form: ${error.errorCode}');
        }
      });
    }
    return _consent();
  }

  @override
  Future<AdsConsent> changeConsent() async {
    await ConsentForm.showPrivacyOptionsForm((error) {
      if (error != null) {
        debugPrint('DriveSaathi ads privacy form: ${error.errorCode}');
      }
    });
    return _consent();
  }

  static Future<AdsConsent> _consent() async {
    final information = ConsentInformation.instance;
    return AdsConsent(
      canRequestAds: await information.canRequestAds(),
      canChange:
          await information.getPrivacyOptionsRequirementStatus() ==
          PrivacyOptionsRequirementStatus.required,
    );
  }

  @override
  Future<void> start() async {
    if (_started) return;
    _started = true;
    // For the whole family: no gambling, alcohol or dating.
    await MobileAds.instance.updateRequestConfiguration(
      RequestConfiguration(maxAdContentRating: MaxAdContentRating.pg),
    );
    await MobileAds.instance.initialize();
  }

  @override
  Future<LoadedBanner?> loadBanner({required int width}) async {
    final loaded = Completer<bool>();
    _GoogleBanner? banner;
    final ad = BannerAd(
      adUnitId: AdIds.banner,
      request: const AdRequest(),
      // Made for lists: as wide as the page, and never higher than this.
      size: AdSize.getInlineAdaptiveBannerAdSize(width, 100),
      listener: BannerAdListener(
        // Both are called again for every new ad in the same place. When there
        // is none, Google leaves the old one.
        onAdLoaded: (_) {
          if (!loaded.isCompleted) loaded.complete(true);
          unawaited(banner?.measure());
        },
        onAdFailedToLoad: (_, error) {
          debugPrint('DriveSaathi banner: ${error.code}');
          if (!loaded.isCompleted) loaded.complete(false);
        },
      ),
    );
    await ad.load();
    if (!await loaded.future.timeout(_patience, onTimeout: () => false)) {
      await ad.dispose();
      return null;
    }
    final size = await _sizeOf(ad);
    if (size == null) {
      await ad.dispose();
      return null;
    }
    return banner = _GoogleBanner(ad, size);
  }

  static Future<Size?> _sizeOf(BannerAd ad) async {
    final size = await ad.getPlatformAdSize();
    return size == null
        ? null
        : Size(size.width.toDouble(), size.height.toDouble());
  }

  @override
  Future<RewardResult> showRewarded() async {
    final loaded = Completer<RewardedAd?>();
    var tooLate = false;
    await RewardedAd.load(
      adUnitId: AdIds.rewarded,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) => tooLate ? ad.dispose() : loaded.complete(ad),
        onAdFailedToLoad: (error) {
          debugPrint('DriveSaathi rewarded ad: ${error.code}');
          if (!tooLate) loaded.complete(null);
        },
      ),
    );
    final ad = await loaded.future.timeout(
      _patience,
      onTimeout: () {
        tooLate = true;
        return null;
      },
    );
    if (ad == null) return RewardResult.noAd;

    final closed = Completer<RewardResult>();
    var earned = false;
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (_) => closed.complete(
        earned ? RewardResult.earned : RewardResult.closedEarly,
      ),
      onAdFailedToShowFullScreenContent: (_, _) =>
          closed.complete(RewardResult.noAd),
    );
    await ad.show(onUserEarnedReward: (_, _) => earned = true);
    final result = await closed.future;
    await ad.dispose();
    return result;
  }
}

class _GoogleBanner implements LoadedBanner {
  _GoogleBanner(this._ad, Size size) : size = ValueNotifier(size);

  final BannerAd _ad;
  bool _isOpen = true;

  @override
  final ValueNotifier<Size> size;

  Future<void> measure() async {
    if (!_isOpen) return;
    final now = await GoogleAds._sizeOf(_ad);
    if (_isOpen && now != null) size.value = now;
  }

  @override
  Widget get view => AdWidget(ad: _ad);

  @override
  void dispose() {
    _isOpen = false;
    size.dispose();
    unawaited(_ad.dispose());
  }
}
