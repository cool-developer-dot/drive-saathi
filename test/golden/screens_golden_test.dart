@Tags(['golden'])
library;

import 'package:drive_saathi/app/app.dart';
import 'package:drive_saathi/app/routes.dart';
import 'package:drive_saathi/domain/country/country_detector.dart';
import 'package:drive_saathi/domain/preferences.dart';
import 'package:drive_saathi/domain/units.dart';
import 'package:drive_saathi/features/dashboard/dashboard_screen.dart';
import 'package:drive_saathi/l10n/gen/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/test_harness.dart';

/// One look of the app: language, region and theme.
class _Variant {
  const _Variant(this.name, this.preferences);

  final String name;
  final AppPreferences preferences;

  String get language => preferences.languageCode!;
}

const _variants = [
  _Variant(
    'en_light',
    AppPreferences(
      languageCode: 'en',
      countryCode: 'PK',
      currencyCode: 'PKR',
      themeMode: ThemeMode.light,
    ),
  ),
  _Variant(
    'en_dark',
    AppPreferences(
      languageCode: 'en',
      countryCode: 'GB',
      currencyCode: 'GBP',
      distanceUnit: DistanceUnit.mi,
      efficiencyUnit: EfficiencyUnit.mpgUk,
      themeMode: ThemeMode.dark,
    ),
  ),
  _Variant(
    'ur_dark',
    AppPreferences(
      languageCode: 'ur',
      countryCode: 'PK',
      currencyCode: 'PKR',
      themeMode: ThemeMode.dark,
    ),
  ),
  _Variant(
    'ar_light',
    AppPreferences(
      languageCode: 'ar',
      countryCode: 'AE',
      currencyCode: 'AED',
      digitStyle: DigitStyle.arabicIndic,
      themeMode: ThemeMode.light,
    ),
  ),
];

Future<void> _pumpApp(
  WidgetTester tester,
  AppPreferences preferences, {
  RegionHints? regionHints,
}) async {
  // A typical 360 × 800 Android phone at 2× density.
  tester.view.physicalSize = const Size(720, 1600);
  tester.view.devicePixelRatio = 2;
  tester.platformDispatcher.accessibilityFeaturesTestValue =
      const FakeAccessibilityFeatures(disableAnimations: true);
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);

  await tester.pumpWidget(
    ProviderScope(
      overrides: testOverrides(
        preferences: preferences,
        regionHints: regionHints,
      ),
      child: const DriveSaathiApp(),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _matchGolden(String name) => expectLater(
  find.byType(MaterialApp),
  matchesGoldenFile('goldens/$name.png'),
);

void main() {
  setUpAll(loadAppFonts);

  for (final variant in _variants) {
    testWidgets('onboarding region step, ${variant.name}', (tester) async {
      await _pumpApp(tester, variant.preferences);
      final l = lookupAppLocalizations(Locale(variant.language));
      await tester.tap(find.text(l.actionContinue));
      await tester.pumpAndSettle();
      await _matchGolden('onboarding_region_${variant.name}');
    });

    testWidgets('onboarding region with no SIM, ${variant.name}', (
      tester,
    ) async {
      await _pumpApp(
        tester,
        variant.preferences,
        regionHints: const RegionHints(timeZone: 'UTC'),
      );
      final l = lookupAppLocalizations(Locale(variant.language));
      await tester.tap(find.text(l.actionContinue));
      await tester.pumpAndSettle();
      await _matchGolden('onboarding_no_sim_${variant.name}');
    });

    testWidgets('dashboard, ${variant.name}', (tester) async {
      await _pumpApp(
        tester,
        variant.preferences.copyWith(
          onboardingDone: true,
          activeVehicleId: testVehicle.id,
        ),
      );
      expect(find.byType(DashboardScreen), findsOneWidget);
      await _matchGolden('dashboard_${variant.name}');
    });

    testWidgets('add fuel with keypad entry, ${variant.name}', (tester) async {
      final prefs = variant.preferences.copyWith(
        onboardingDone: true,
        activeVehicleId: testVehicle.id,
      );
      await _pumpApp(tester, prefs);
      GoRouter.of(tester.element(find.byType(DashboardScreen)))
          .push(AppRoutes.addFuel);
      await tester.pumpAndSettle();

      final arabicDigits = prefs.digitStyle == DigitStyle.arabicIndic;
      for (final digit in '5000'.split('')) {
        final label = arabicDigits
            ? String.fromCharCode(0x0660 + int.parse(digit))
            : digit;
        await tester.tap(find.text(label).last);
        await tester.pump();
      }
      await tester.pumpAndSettle();
      await _matchGolden('add_fuel_${variant.name}');
    });
  }
}
