import 'dart:ui' show Locale, PlatformDispatcher;

import 'package:flutter/services.dart';

import '../domain/country/country_detector.dart';

/// Phone facts that decide whether frosted glass is affordable.
class DeviceCapabilities {
  const DeviceCapabilities({
    required this.totalRamBytes,
    required this.powerSaveMode,
    required this.lowRamDevice,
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

  /// Phones sold as "3 GB" report about 2.8 GB; "4 GB" phones report 3.6 GB+.
  static const int _lowRamThresholdBytes = 3584 * 1024 * 1024;

  bool get isLowRam =>
      lowRamDevice ||
      (totalRamBytes > 0 && totalRamBytes <= _lowRamThresholdBytes);

  bool get canAffordGlass => !isLowRam && !powerSaveMode;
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
      );
    } on MissingPluginException {
      return DeviceCapabilities.unknown;
    } on PlatformException {
      return DeviceCapabilities.unknown;
    }
  }
}
