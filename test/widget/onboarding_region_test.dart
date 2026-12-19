import 'package:drive_saathi/app/app.dart';
import 'package:drive_saathi/core/widgets/pill_button.dart';
import 'package:drive_saathi/data/repositories/settings_store.dart';
import 'package:drive_saathi/domain/country/country_detector.dart';
import 'package:drive_saathi/domain/preferences.dart';
import 'package:drive_saathi/l10n/gen/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/test_harness.dart';

/// The region step for phones the SIM cannot speak for: no SIM, roaming, or
/// only a time zone to go on.
void main() {
  final en = lookupAppLocalizations(const Locale('en'));

  Future<void> openRegionStep(
    WidgetTester tester,
    RegionHints hints, {
    MemorySettingsStore? store,
  }) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await tester.pumpWidget(
      ProviderScope(
        overrides: testOverrides(
          preferences: const AppPreferences(languageCode: 'en'),
          store: store,
          regionHints: hints,
        ),
        child: const DriveSaathiApp(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text(en.actionContinue));
    await tester.pumpAndSettle();
  }

  VoidCallback? continueAction(WidgetTester tester) => tester
      .widget<PillButton>(find.widgetWithText(PillButton, en.actionContinue))
      .onPressed;

  testWidgets('no SIM and no usable time zone: the user must choose', (
    tester,
  ) async {
    final store = MemorySettingsStore();
    await openRegionStep(
      tester,
      const RegionHints(timeZone: 'UTC', localeLanguage: 'en'),
      store: store,
    );

    expect(find.text(en.onboardingRegionAskTitle), findsOneWidget);
    expect(find.text(en.regionSourceUnknown), findsOneWidget);
    expect(find.text(en.countryPlaceholder), findsOneWidget);
    // No silent default: no currency or units until a country is chosen.
    expect(find.textContaining('PKR'), findsNothing);
    expect(find.text(en.fieldDistanceUnit), findsNothing);
    expect(continueAction(tester), isNull);

    for (final name in ['Pakistan', 'United Arab Emirates', 'Saudi Arabia']) {
      expect(find.widgetWithText(ChoiceChip, name), findsOneWidget);
    }
    await tester.tap(find.widgetWithText(ChoiceChip, 'United Arab Emirates'));
    await tester.pumpAndSettle();

    // Currency and units fold into one short line, open on request.
    expect(find.text('AED · km · km/L'), findsOneWidget);
    expect(find.text(en.fieldDistanceUnit), findsNothing);
    expect(continueAction(tester), isNotNull);

    await tester.tap(find.text(en.actionChange));
    await tester.pumpAndSettle();
    expect(find.text(en.fieldCurrency), findsOneWidget);
    expect(find.text(en.fieldDistanceUnit), findsOneWidget);

    await tester.tap(find.text(en.actionContinue));
    await tester.pumpAndSettle();
    expect(find.text(en.onboardingVehicleTitle), findsOneWidget);
  });

  testWidgets('the full country list is one tap away', (tester) async {
    await openRegionStep(tester, const RegionHints());

    await tester.tap(find.text(en.countryPlaceholder));
    await tester.pumpAndSettle();
    // The sheet's list is the last scrollable on screen.
    await tester.scrollUntilVisible(
      find.text('Germany'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text('Germany'));
    await tester.pumpAndSettle();

    expect(find.textContaining('EUR ·'), findsOneWidget);
    expect(continueAction(tester), isNotNull);
  });

  testWidgets('picking another country drops "Detected from your SIM"', (
    tester,
  ) async {
    await openRegionStep(tester, const RegionHints(simCountry: 'us'));
    expect(find.text(en.regionSourceSim), findsOneWidget);

    await tester.tap(find.text('United States'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Saudi Arabia').last);
    await tester.pumpAndSettle();

    expect(find.text(en.regionSourceSim), findsNothing);
    expect(find.text(en.regionSourceUnknown), findsOneWidget);
    expect(find.textContaining('SAR ·'), findsOneWidget);

    // Going back to the detected country brings the SIM line back.
    await tester.tap(find.text('Saudi Arabia'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('United States').last);
    await tester.pumpAndSettle();
    expect(find.text(en.regionSourceSim), findsOneWidget);
  });

  testWidgets('roaming: suggests where the phone is, one tap to switch', (
    tester,
  ) async {
    await openRegionStep(
      tester,
      const RegionHints(simCountry: 'pk', networkCountry: 'ae'),
    );

    expect(find.text(en.regionSourceRoaming), findsOneWidget);
    expect(find.textContaining('AED'), findsOneWidget);
    expect(continueAction(tester), isNotNull);

    await tester.tap(find.widgetWithText(ChoiceChip, 'Pakistan'));
    await tester.pumpAndSettle();
    expect(find.textContaining('PKR ·'), findsOneWidget);
  });

  testWidgets('no SIM but a known time zone: pre-filled, flagged to check', (
    tester,
  ) async {
    await openRegionStep(tester, const RegionHints(timeZone: 'Asia/Riyadh'));

    expect(find.text(en.onboardingRegionTitle), findsOneWidget);
    expect(find.text(en.regionSourceTimeZone), findsOneWidget);
    expect(find.text('Saudi Arabia'), findsOneWidget);
    expect(find.textContaining('SAR'), findsOneWidget);
    expect(continueAction(tester), isNotNull);
  });
}
