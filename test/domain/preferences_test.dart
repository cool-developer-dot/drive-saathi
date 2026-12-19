import 'package:drive_saathi/domain/preferences.dart';
import 'package:drive_saathi/domain/units.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('preferences survive a round trip through the settings table', () {
    const prefs = AppPreferences(
      languageCode: 'ar',
      countryCode: 'AE',
      currencyCode: 'AED',
      distanceUnit: DistanceUnit.km,
      efficiencyUnit: EfficiencyUnit.litresPer100Km,
      digitStyle: DigitStyle.arabicIndic,
      themeMode: ThemeMode.dark,
      reduceTransparency: true,
      onboardingDone: true,
      activeVehicleId: 'v1',
    );
    final back = AppPreferences.fromMap(prefs.toMap());
    expect(back.languageCode, 'ar');
    expect(back.countryCode, 'AE');
    expect(back.currencyCode, 'AED');
    expect(back.efficiencyUnit, EfficiencyUnit.litresPer100Km);
    expect(back.digitStyle, DigitStyle.arabicIndic);
    expect(back.themeMode, ThemeMode.dark);
    expect(back.reduceTransparency, isTrue);
    expect(back.onboardingDone, isTrue);
    expect(back.activeVehicleId, 'v1');
  });

  test('unknown or missing values fall back to safe defaults', () {
    final prefs = AppPreferences.fromMap(const {'distance_unit': 'parsecs'});
    expect(prefs.distanceUnit, DistanceUnit.km);
    expect(prefs.onboardingDone, isFalse);
    expect(prefs.languageCode, isNull);
  });
}
