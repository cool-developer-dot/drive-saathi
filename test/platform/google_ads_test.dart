import 'package:drive_saathi/platform/ads_platform.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
// How the plugin talks to Android; there is no public name for it.
// ignore: implementation_imports
import 'package:google_mobile_ads/src/ad_instance_manager.dart';

void main() {
  final messenger =
      TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger;
  final channel = instanceManager.channel;
  late AdSize sizeNow;
  late int adId;

  /// What Android says about the ad. Returns what the app answered.
  Future<Object?> happens(String event) async {
    ByteData? answer;
    await messenger.handlePlatformMessage(
      channel.name,
      channel.codec.encodeMethodCall(
        MethodCall('onAdEvent', {'adId': adId, 'eventName': event}),
      ),
      (data) => answer = data,
    );
    await pumpEventQueue();
    return channel.codec.decodeEnvelope(answer!);
  }

  setUp(() {
    sizeNow = const AdSize(width: 328, height: 60);
    messenger.setMockMethodCallHandler(channel, (call) async {
      switch (call.method) {
        case 'loadBannerAd':
          adId = (call.arguments as Map)['adId'] as int;
        case 'getAdSize':
          return sizeNow;
      }
      return null;
    });
  });
  tearDown(() => messenger.setMockMethodCallHandler(channel, null));

  test('Google shows new ads in the same place, with another height', () async {
    final loading = GoogleAds().loadBanner(width: 328);
    await pumpEventQueue();
    await happens('onAdLoaded');
    final banner = (await loading)!;
    expect(banner.size.value, const Size(328, 60));

    sizeNow = const AdSize(width: 328, height: 90);
    await happens('onAdLoaded');
    expect(banner.size.value, const Size(328, 90));

    banner.dispose();
    await happens('onAdLoaded');
  });
}
