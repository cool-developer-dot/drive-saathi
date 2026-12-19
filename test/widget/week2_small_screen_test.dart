import 'package:drive_saathi/app/routes.dart';
import 'package:drive_saathi/core/widgets/pill_button.dart';
import 'package:drive_saathi/data/db/app_database.dart';
import 'package:drive_saathi/domain/preferences.dart';
import 'package:drive_saathi/features/history/history_screen.dart';
import 'package:drive_saathi/l10n/gen/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/app_pump.dart';
import '../helpers/sample_data.dart';
import '../helpers/test_harness.dart';

/// Week 2 exit check: every new screen fits a 5.5-inch phone (360 x 640 dp)
/// in all three languages, also with larger text. Any overflow fails the
/// test, and the main button must stay tappable.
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
  const small = Size(360, 640);

  void expectTappable(Finder finder, String reason) =>
      expect(finder.hitTestable(), findsWidgets, reason: reason);

  for (final MapEntry(key: language, value: prefs) in languages.entries) {
    final l = lookupAppLocalizations(Locale(language));
    for (final textScale in [1.0, 1.3]) {
      final name = '$language, text x$textScale';

      Future<AppDatabase> pump(WidgetTester tester, {Seed seed = Seed.logs}) =>
          pumpAppWithData(
            tester,
            prefs,
            seed: seed,
            size: small,
            textScale: textScale,
          );

      testWidgets('vehicles list and switcher, $name', (tester) async {
        await pump(tester);
        await tester.tap(find.text('Honda City').first);
        await tester.pumpAndSettle();
        expectTappable(find.text(l.actionManageVehicles), 'switcher');
        await tester.tap(find.text(l.actionManageVehicles));
        await tester.pumpAndSettle();
        expectTappable(find.text(l.actionAddVehicle), 'vehicles');
      });

      testWidgets('vehicles empty, $name', (tester) async {
        await pump(tester, seed: Seed.none);
        await pushRoute(tester, AppRoutes.vehicles);
        expectTappable(find.text(l.actionAddVehicle), 'vehicles empty');
      });

      testWidgets('vehicle add and edit, $name', (tester) async {
        await pump(tester);
        await pushRoute(tester, AppRoutes.addVehicle);
        expectTappable(find.text(l.actionSave), 'vehicle add');
        await tester.tap(find.byTooltip(l.actionClose));
        await tester.pumpAndSettle();
        await pushRoute(tester, AppRoutes.edit(AppRoutes.editVehicle, cityId));
        expectTappable(find.text(l.actionSave), 'vehicle edit');
      });

      testWidgets('history, $name', (tester) async {
        await pump(tester);
        await goRoute(tester, AppRoutes.history);
        expectTappable(find.byType(HistoryRow), 'history');
        expectTappable(find.text(l.filterAll), 'history filters');
      });

      testWidgets('history empty, $name', (tester) async {
        await pump(tester, seed: Seed.vehicleOnly);
        await goRoute(tester, AppRoutes.history);
        expect(find.text(l.historyEmptyTitle), findsOneWidget);
        expectTappable(
          find.descendant(
            of: find.byType(HistoryScreen),
            matching: find.byType(PillButton),
          ),
          'history empty',
        );
      });

      for (final form in [
        AppRoutes.addFuel,
        AppRoutes.addExpense,
        AppRoutes.addService,
        AppRoutes.addOdometer,
      ]) {
        testWidgets('$form, $name', (tester) async {
          await pump(tester);
          await pushRoute(tester, form);
          expectTappable(find.text(l.actionSave), form);
          expectTappable(find.text('7'), '$form keypad');
        });
      }

      testWidgets('fuel edit, $name', (tester) async {
        final db = await pump(tester);
        final fill = await tester.runAsync(
          () => (db.select(db.fuelLogs)..limit(1)).getSingle(),
        );
        await pushRoute(tester, AppRoutes.edit(AppRoutes.addFuel, fill!.id));
        expectTappable(find.text(l.actionSave), 'fuel edit');
      });
    }
  }
}
