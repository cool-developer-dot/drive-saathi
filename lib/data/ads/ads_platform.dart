import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// What Google's consent form allows.
class AdsConsent {
  const AdsConsent({required this.canRequestAds, required this.canChange});

  static const no = AdsConsent(canRequestAds: false, canChange: false);

  /// Only then may the app even start the ads library.
  final bool canRequestAds;

  /// The law here lets the driver change the answer at any time, so Settings
  /// needs a button for it.
  final bool canChange;
}

/// A banner that has arrived and can be shown once.
abstract interface class LoadedBanner {
  /// Changes when Google shows a new ad in the same place, which it does by
  /// itself about once a minute.
  ValueListenable<Size> get size;
  Widget get view;
  void dispose();
}

enum RewardResult {
  /// Watched to the end.
  earned,
  closedEarly,

  /// No internet, or no ad for this driver now.
  noAd,
}

/// Google's ads and its consent form, behind an interface so that tests and
/// most of the app know nothing about them.
abstract interface class AdsPlatform {
  /// Asks Google whether a consent form is needed here, and shows it if so.
  Future<AdsConsent> askConsent();

  /// Opens the form again, from Settings.
  Future<AdsConsent> changeConsent();

  /// Only after consent. May be called again.
  Future<void> start();

  /// Null when there is no ad.
  Future<LoadedBanner?> loadBanner({required int width});

  Future<RewardResult> showRewarded();
}

/// No ads at all, for a build without real ad ids.
class NoAdsPlatform implements AdsPlatform {
  const NoAdsPlatform();

  @override
  Future<AdsConsent> askConsent() async => AdsConsent.no;

  @override
  Future<AdsConsent> changeConsent() async => AdsConsent.no;

  @override
  Future<void> start() async {}

  @override
  Future<LoadedBanner?> loadBanner({required int width}) async => null;

  @override
  Future<RewardResult> showRewarded() async => RewardResult.noAd;
}
