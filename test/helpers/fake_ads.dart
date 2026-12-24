import 'package:drive_saathi/data/ads/ads_platform.dart';
import 'package:material_ui/material_ui.dart';

/// Google's ads and consent form, without Google.
class FakeAds implements AdsPlatform {
  FakeAds({
    this.consent = const AdsConsent(canRequestAds: true, canChange: false),
    this.reward = RewardResult.earned,
    this.hasBanner = true,
  });

  AdsConsent consent;
  RewardResult reward;
  bool hasBanner;

  /// Everything asked of Google, in order.
  final calls = <String>[];
  int openBanners = 0;
  FakeBanner? last;

  @override
  Future<AdsConsent> askConsent() async {
    calls.add('consent');
    return consent;
  }

  @override
  Future<AdsConsent> changeConsent() async {
    calls.add('change');
    return consent;
  }

  @override
  Future<void> start() async => calls.add('start');

  @override
  Future<LoadedBanner?> loadBanner({required int width}) async {
    calls.add('banner $width');
    if (!hasBanner) return null;
    openBanners++;
    return last = FakeBanner(Size(width.toDouble(), 60), () => openBanners--);
  }

  @override
  Future<RewardResult> showRewarded() async {
    calls.add('rewarded');
    return reward;
  }
}

class FakeBanner implements LoadedBanner {
  FakeBanner(Size size, this._onDispose) : size = ValueNotifier(size);

  final VoidCallback _onDispose;

  @override
  final ValueNotifier<Size> size;

  @override
  Widget get view => const ColoredBox(
    color: Color(0xFFE8EAED),
    child: Center(child: Icon(Icons.image, color: Color(0xFF80868B))),
  );

  @override
  void dispose() => _onDispose();
}
