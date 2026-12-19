import 'package:material_ui/material_ui.dart' show ThemeMode;

import 'units.dart';

/// User preferences, stored as key-value pairs in the settings table.
class AppPreferences {
  const AppPreferences({
    this.languageCode,
    this.countryCode,
    this.currencyCode,
    this.distanceUnit = DistanceUnit.km,
    this.efficiencyUnit = EfficiencyUnit.kmPerLitre,
    this.digitStyle = DigitStyle.western,
    this.themeMode = ThemeMode.system,
    this.reduceTransparency = false,
    this.onboardingDone = false,
    this.activeVehicleId,
  });

  final String? languageCode;
  final String? countryCode;
  final String? currencyCode;
  final DistanceUnit distanceUnit;
  final EfficiencyUnit efficiencyUnit;
  final DigitStyle digitStyle;
  final ThemeMode themeMode;
  final bool reduceTransparency;
  final bool onboardingDone;
  final String? activeVehicleId;

  AppPreferences copyWith({
    String? languageCode,
    String? countryCode,
    String? currencyCode,
    DistanceUnit? distanceUnit,
    EfficiencyUnit? efficiencyUnit,
    DigitStyle? digitStyle,
    ThemeMode? themeMode,
    bool? reduceTransparency,
    bool? onboardingDone,
    String? activeVehicleId,
  }) {
    return AppPreferences(
      languageCode: languageCode ?? this.languageCode,
      countryCode: countryCode ?? this.countryCode,
      currencyCode: currencyCode ?? this.currencyCode,
      distanceUnit: distanceUnit ?? this.distanceUnit,
      efficiencyUnit: efficiencyUnit ?? this.efficiencyUnit,
      digitStyle: digitStyle ?? this.digitStyle,
      themeMode: themeMode ?? this.themeMode,
      reduceTransparency: reduceTransparency ?? this.reduceTransparency,
      onboardingDone: onboardingDone ?? this.onboardingDone,
      activeVehicleId: activeVehicleId ?? this.activeVehicleId,
    );
  }

  Map<String, String> toMap() => {
    _Keys.language: ?languageCode,
    _Keys.country: ?countryCode,
    _Keys.currency: ?currencyCode,
    _Keys.distanceUnit: distanceUnit.name,
    _Keys.efficiencyUnit: efficiencyUnit.name,
    _Keys.digitStyle: digitStyle.name,
    _Keys.themeMode: themeMode.name,
    _Keys.reduceTransparency: '$reduceTransparency',
    _Keys.onboardingDone: '$onboardingDone',
    _Keys.activeVehicle: ?activeVehicleId,
  };

  factory AppPreferences.fromMap(Map<String, String> map) {
    T byName<T extends Enum>(List<T> values, String? name, T fallback) =>
        values.where((v) => v.name == name).firstOrNull ?? fallback;

    return AppPreferences(
      languageCode: map[_Keys.language],
      countryCode: map[_Keys.country],
      currencyCode: map[_Keys.currency],
      distanceUnit: byName(
        DistanceUnit.values,
        map[_Keys.distanceUnit],
        DistanceUnit.km,
      ),
      efficiencyUnit: byName(
        EfficiencyUnit.values,
        map[_Keys.efficiencyUnit],
        EfficiencyUnit.kmPerLitre,
      ),
      digitStyle: byName(
        DigitStyle.values,
        map[_Keys.digitStyle],
        DigitStyle.western,
      ),
      themeMode: byName(
        ThemeMode.values,
        map[_Keys.themeMode],
        ThemeMode.system,
      ),
      reduceTransparency: map[_Keys.reduceTransparency] == 'true',
      onboardingDone: map[_Keys.onboardingDone] == 'true',
      activeVehicleId: map[_Keys.activeVehicle],
    );
  }
}

abstract final class _Keys {
  static const language = 'language';
  static const country = 'country';
  static const currency = 'currency';
  static const distanceUnit = 'distance_unit';
  static const efficiencyUnit = 'efficiency_unit';
  static const digitStyle = 'digit_style';
  static const themeMode = 'theme_mode';
  static const reduceTransparency = 'reduce_transparency';
  static const onboardingDone = 'onboarding_done';
  static const activeVehicle = 'active_vehicle_id';
}
