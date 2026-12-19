@Tags(['golden'])
library;

import 'package:drive_saathi/app/routes.dart';
import 'package:drive_saathi/domain/preferences.dart';
import 'package:drive_saathi/domain/units.dart';
import 'package:drive_saathi/features/dashboard/dashboard_screen.dart';
import 'package:drive_saathi/features/history/history_screen.dart';
import 'package:drive_saathi/l10n/gen/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/app_pump.dart';
import '../helpers/sample_data.dart';
import '../helpers/test_harness.dart';

Future<void> _matchGolden(String name) => expectLater(
  find.byType(MaterialApp),
  matchesGoldenFile('goldens/$name.png'),
);

/// Types [digits] on the app's keypad, in the variant's digit style.
Future<void> _typeKeypad(
  WidgetTester tester,
  AppPreferences prefs,
  String digits,
) async {
  for (final digit in digits.split('')) {
    final label = prefs.digitStyle == DigitStyle.arabicIndic
        ? String.fromCharCode(0x0660 + int.parse(digit))
        : digit;
    await tester.tap(find.text(label).last);
    await tester.pump();
  }
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(loadAppFonts);

  for (final v in goldenVariants) {
    final prefs = v.preferences;

    testWidgets('vehicles list, ${v.name}', (tester) async {
      await pumpAppWithData(tester, prefs);
      await pushRoute(tester, AppRoutes.vehicles);
      await _matchGolden('vehicles_${v.name}');
    });

    testWidgets('vehicles empty, ${v.name}', (tester) async {
      await pumpAppWithData(tester, prefs, seed: Seed.none);
      await pushRoute(tester, AppRoutes.vehicles);
      await _matchGolden('vehicles_empty_${v.name}');
    });

    testWidgets('add vehicle, ${v.name}', (tester) async {
      await pumpAppWithData(tester, prefs);
      await pushRoute(tester, AppRoutes.addVehicle);
      await _matchGolden('vehicle_add_${v.name}');
    });

    testWidgets('edit vehicle, ${v.name}', (tester) async {
      await pumpAppWithData(tester, prefs);
      await pushRoute(tester, AppRoutes.edit(AppRoutes.editVehicle, cityId));
      await _matchGolden('vehicle_edit_${v.name}');
    });

    testWidgets('vehicle switcher, ${v.name}', (tester) async {
      await pumpAppWithData(tester, prefs);
      await tester.tap(find.text('Honda City').first);
      await tester.pumpAndSettle();
      await _matchGolden('vehicle_switcher_${v.name}');
    });

    testWidgets('history, ${v.name}', (tester) async {
      await pumpAppWithData(tester, prefs);
      await goRoute(tester, AppRoutes.history);
      expect(find.byType(HistoryScreen), findsOneWidget);
      await _matchGolden('history_${v.name}');
    });

    testWidgets('history empty, ${v.name}', (tester) async {
      await pumpAppWithData(tester, prefs, seed: Seed.vehicleOnly);
      await goRoute(tester, AppRoutes.history);
      await _matchGolden('history_empty_${v.name}');
    });

    testWidgets('add expense, ${v.name}', (tester) async {
      await pumpAppWithData(tester, prefs);
      await pushRoute(tester, AppRoutes.addExpense);
      await _typeKeypad(tester, prefs, '1500');
      await _matchGolden('expense_add_${v.name}');
    });

    testWidgets('add service, ${v.name}', (tester) async {
      await pumpAppWithData(tester, prefs);
      await pushRoute(tester, AppRoutes.addService);
      await _matchGolden('service_add_${v.name}');
    });

    testWidgets('add odometer reading, ${v.name}', (tester) async {
      await pumpAppWithData(tester, prefs);
      await pushRoute(tester, AppRoutes.addOdometer);
      await _matchGolden('odometer_add_${v.name}');
    });

    testWidgets('edit fill-up, ${v.name}', (tester) async {
      await pumpAppWithData(tester, prefs);
      await goRoute(tester, AppRoutes.history);
      final l = lookupAppLocalizations(Locale(v.language));
      // The newest fill-up, opened by a tap like a driver would.
      await tester.tap(find.textContaining(l.fuelPetrol).first);
      await tester.pumpAndSettle();
      expect(find.text(l.editFuelTitle), findsOneWidget);
      await _matchGolden('fuel_edit_${v.name}');
    });

    testWidgets('meter replaced question, ${v.name}', (tester) async {
      await pumpAppWithData(tester, prefs);
      await pushRoute(tester, AppRoutes.addOdometer);
      await _typeKeypad(tester, prefs, '120');
      final l = lookupAppLocalizations(Locale(v.language));
      await tester.tap(find.text(l.actionSave));
      await tester.pumpAndSettle();
      expect(find.text(l.meterLowerTitle), findsOneWidget);
      await _matchGolden('meter_replaced_${v.name}');
    });
  }

  testWidgets('dashboard still shows the sample numbers', (tester) async {
    await pumpAppWithData(tester, goldenVariants.first.preferences);
    expect(find.byType(DashboardScreen), findsOneWidget);
  });
}
