import 'package:drive_saathi/app/app.dart';
import 'package:drive_saathi/app/routes.dart';
import 'package:drive_saathi/domain/country/country_detector.dart';
import 'package:drive_saathi/domain/preferences.dart';
import 'package:drive_saathi/features/dashboard/dashboard_screen.dart';
import 'package:drive_saathi/features/fuel/add_fuel_screen.dart';
import 'package:drive_saathi/l10n/gen/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/test_harness.dart';

/// Week 1 exit check: every key screen fits a 5.5-inch phone (360 x 640 dp)
/// in all three languages, also with the phone's text made larger. Any
/// overflow fails the test, and the main button must stay tappable.
void main() {
  setUpAll(loadAppFonts);

  const languages = {
    'en': AppPreferences(
      languageCode: 'en',
      countryCode: 'PK',
      currencyCode: 'PKR',
    ),
    'ur': AppPreferences(
      languageCode: 'ur',
      countryCode: 'PK',
      currencyCode: 'PKR',
    ),
    'ar': AppPreferences(
      languageCode: 'ar',
      countryCode: 'AE',
      currencyCode: 'AED',
    ),
  };

  Future<void> pumpSmallPhone(
    WidgetTester tester,
    AppPreferences preferences, {
    required double textScale,
    RegionHints? regionHints,
  }) async {
    tester.view.physicalSize = const Size(720, 1280);
    tester.view.devicePixelRatio = 2;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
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

  void expectTappable(String label) =>
      expect(find.text(label).hitTestable(), findsOneWidget, reason: label);

  for (final MapEntry(key: language, value: prefs) in languages.entries) {
    final l = lookupAppLocalizations(Locale(language));
    for (final textScale in [1.0, 1.3]) {
      final name = '$language, text x$textScale';

      testWidgets('onboarding, every step, $name', (tester) async {
        await pumpSmallPhone(tester, prefs, textScale: textScale);
        expectTappable(l.actionContinue);

        await tester.tap(find.text(l.actionContinue));
        await tester.pumpAndSettle();
        expectTappable(l.actionContinue);
        await tester.tap(find.text(l.actionChange));
        await tester.pumpAndSettle();
        expectTappable(l.actionContinue);

        await tester.tap(find.text(l.actionContinue));
        await tester.pumpAndSettle();
        expect(find.text(l.onboardingVehicleTitle), findsOneWidget);
        expectTappable(l.actionStart);
      });

      testWidgets('onboarding with no SIM, $name', (tester) async {
        await pumpSmallPhone(
          tester,
          prefs,
          textScale: textScale,
          regionHints: const RegionHints(timeZone: 'UTC'),
        );
        await tester.tap(find.text(l.actionContinue));
        await tester.pumpAndSettle();
        expect(find.text(l.onboardingRegionAskTitle), findsOneWidget);
        expectTappable(l.countryPlaceholder);
        expectTappable(l.actionContinue);
      });

      testWidgets('dashboard, $name', (tester) async {
        await pumpSmallPhone(
          tester,
          prefs.copyWith(onboardingDone: true, activeVehicleId: testVehicle.id),
          textScale: textScale,
        );
        expect(find.byType(DashboardScreen), findsOneWidget);
      });

      testWidgets('add fuel, $name', (tester) async {
        await pumpSmallPhone(
          tester,
          prefs.copyWith(onboardingDone: true, activeVehicleId: testVehicle.id),
          textScale: textScale,
        );
        GoRouter.of(tester.element(find.byType(DashboardScreen)))
            .push(AppRoutes.addFuel);
        await tester.pumpAndSettle();
        expectTappable(l.actionSave);

        // Every box scrolls fully into view above the keypad when tapped.
        final form = tester.getRect(find.byType(ListView).first);
        final list = find.byType(ListView).first;
        for (var i = 0; i < 4; i++) {
          final tile = find.byType(FuelEntryTile).at(i);
          // Scroll by hand until a strip of the box shows, as a user would,
          // then tap that strip; the app must bring the whole box into view.
          Rect shown() => tile.evaluate().isEmpty
              ? Rect.zero
              : tester.getRect(tile).intersect(form);
          for (var n = 0; n < 20 && shown().height < 12; n++) {
            await tester.drag(list, const Offset(0, -40));
            await tester.pumpAndSettle();
          }
          await tester.tapAt(shown().center);
          await tester.pumpAndSettle();
          final rect = tester.getRect(tile);
          expect(rect.top, greaterThanOrEqualTo(form.top - 0.5), reason: '$i');
          expect(
            rect.bottom,
            lessThanOrEqualTo(form.bottom + 0.5),
            reason: '$i',
          );
        }
      });
    }
  }
}
