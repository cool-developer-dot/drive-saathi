import 'dart:ui' show Locale, PlatformDispatcher;

import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter/services.dart';

import '../domain/country/country_detector.dart';

/// Phone facts that decide whether frosted glass is affordable, whether a
/// banner can be seen, and whether this build knows a Firebase project.
class DeviceCapabilities {
  const DeviceCapabilities({
    required this.totalRamBytes,
    required this.powerSaveMode,
    required this.lowRamDevice,
    this.hasFirebase = false,
    this.maker,
    this.androidApi = 0,
  });

  /// Assumes a capable phone when the platform cannot tell us.
  static const unknown = DeviceCapabilities(
    totalRamBytes: 0,
    powerSaveMode: false,
    lowRamDevice: false,
  );

  final int totalRamBytes;
  final bool powerSaveMode;
  final bool lowRamDevice;
  final bool hasFirebase;

  /// The phone's manufacturer as Android names it.
  final String? maker;

  /// Android's own number for its version: 29 is Android 10. 0 when unknown.
  final int androidApi;

  /// Phones sold as "3 GB" report about 2.8 GB; "4 GB" phones report 3.6 GB+.
  static const int _lowRamThresholdBytes = 3584 * 1024 * 1024;

  bool get isLowRam =>
      lowRamDevice ||
      (totalRamBytes > 0 && totalRamBytes <= _lowRamThresholdBytes);

  bool get canAffordGlass => !isLowRam && !powerSaveMode;

  /// Up to Android 9 Google's banner stayed empty on every test phone: only
  /// the room for it showed. Flutter draws other apps' views in a new way from
  /// Android 10. Videos have a page of their own and play everywhere.
  static const int _firstWithBanners = 29;

  bool get canDrawBanners => androidApi == 0 || androidApi >= _firstWithBanners;
}

/// Talks to MainActivity.kt over a method channel.
class DeviceChannel {
  const DeviceChannel();

  static const _channel = MethodChannel('com.drivesaathi.app/device');

  Future<RegionHints> regionHints() async {
    final locale = PlatformDispatcher.instance.locale;
    try {
      final map = await _channel.invokeMapMethod<String, Object?>(
        'regionHints',
      );
      return RegionHints(
        simCountry: map?['simCountry'] as String?,
        networkCountry: map?['networkCountry'] as String?,
        timeZone: map?['timeZone'] as String?,
        localeCountry: (map?['localeCountry'] as String?) ?? locale.countryCode,
        localeLanguage:
            (map?['localeLanguage'] as String?) ?? locale.languageCode,
      );
    } on MissingPluginException {
      return _localeOnly(locale);
    } on PlatformException {
      return _localeOnly(locale);
    }
  }

  /// Opens a web page or a new email in another app. False when no app can.
  Future<bool> openLink(Uri link) async {
    try {
      return await _channel.invokeMethod<bool>('openLink', '$link') ?? false;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }

  /// Opens the phone's own page about this app, with its battery setting.
  Future<void> openAppSettings() async {
    try {
      await _channel.invokeMethod<void>('openAppSettings');
    } on MissingPluginException {
      // Not on a phone.
    } on PlatformException catch (error) {
      debugPrint('DriveSaathi app settings: ${error.code}');
    }
  }

  /// From now on a crash on Android's side is reported without its wording.
  /// Throws if that cannot be done, so that reports then stay off.
  Future<void> cleanCrashes() => _channel.invokeMethod<void>('cleanCrashes');

  /// Deletes crash reports that were not sent yet.
  Future<void> deleteCrashReports() =>
      _channel.invokeMethod<void>('deleteCrashReports');

  static RegionHints _localeOnly(Locale locale) => RegionHints(
    localeCountry: locale.countryCode,
    localeLanguage: locale.languageCode,
  );

  Future<DeviceCapabilities> capabilities() async {
    try {
      final map = await _channel.invokeMapMethod<String, Object?>(
        'capabilities',
      );
      if (map == null) return DeviceCapabilities.unknown;
      return DeviceCapabilities(
        totalRamBytes: (map['totalRamBytes'] as num?)?.toInt() ?? 0,
        powerSaveMode: map['powerSaveMode'] as bool? ?? false,
        lowRamDevice: map['lowRamDevice'] as bool? ?? false,
        hasFirebase: map['hasFirebase'] as bool? ?? false,
        maker: map['maker'] as String?,
        androidApi: (map['androidApi'] as num?)?.toInt() ?? 0,
      );
    } on MissingPluginException {
      return DeviceCapabilities.unknown;
    } on PlatformException {
      return DeviceCapabilities.unknown;
    }
  }
}
