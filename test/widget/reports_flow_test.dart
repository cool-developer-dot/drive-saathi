import 'package:drive_saathi/app/routes.dart';
import 'package:drive_saathi/core/format/app_formatters.dart';
import 'package:drive_saathi/data/repositories/expense_repository.dart';
import 'package:drive_saathi/data/repositories/vehicle_repository.dart';
import 'package:drive_saathi/domain/country/currency.dart';
import 'package:drive_saathi/domain/enums.dart';
import 'package:drive_saathi/l10n/gen/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/app_pump.dart';
import '../helpers/sample_data.dart';

final _languages = [goldenVariants[0], goldenVariants[2], goldenVariants[3]];

Future<void> _tapText(WidgetTester tester, String text) async {
  final finder = find.text(text).last;
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  for (final v in _languages) {
    final l = lookupAppLocalizations(Locale(v.language));
    final f = AppFormatters(
      languageCode: v.language,
      currency: CurrencyInfo.of(v.currency),
      distanceUnit: v.preferences.distanceUnit,
      efficiencyUnit: v.preferences.efficiencyUnit,
      digitStyle: v.preferences.digitStyle,
    );

    group(v.name, () {
      testWidgets('vehicle and period filters change the totals', (
        tester,
      ) async {
        await pumpAppWithData(
          tester,
          v.preferences,
          seed: Seed.full,
          size: const Size(360, 2400),
        );
        await goRoute(tester, AppRoutes.reports);

        // All vehicles, 6 months: city car 48,383 + bike 1,092.
        expect(find.text(f.money(4947500)), findsWidgets);
        expect(find.text(l.reportSpent), findsOneWidget);

        await _tapText(tester, 'Honda CD 70');
        expect(find.text(f.money(109200)), findsWidgets);
        expect(find.text(f.money(4947500)), findsNothing);

        await _tapText(tester, 'Honda City');
        expect(find.text(f.money(4838300)), findsWidgets);
        // Fuel 31,383 · service 6,500 · token tax 10,500.
        expect(find.text(l.sliceFuel), findsWidgets);
        expect(find.text(f.money(3138300)), findsOneWidget);
        // Each amount sits in its own slice's row of the donut legend.
        Finder legendRow(String label) => find
            .ancestor(of: find.text(label), matching: find.byType(Row))
            .first;
        expect(
          find.descendant(
            of: legendRow(l.sliceMaintenance),
            matching: find.text(f.money(650000)),
          ),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: legendRow(l.sliceInsuranceTax),
            matching: find.text(f.money(1050000)),
          ),
          findsOneWidget,
        );

        await _tapText(tester, f.digits(l.periodLastYear));
        expect(find.text(l.reportNothingInPeriod), findsOneWidget);
        expect(find.text(l.reportWhereTitle), findsNothing);

        await _tapText(tester, f.digits(l.periodLast12Months));
        expect(find.text(f.money(4838300)), findsWidgets);
      });

      testWidgets('a record in another currency is left out and counted', (
        tester,
      ) async {
        final db = await pumpAppWithData(
          tester,
          v.preferences,
          seed: Seed.full,
          size: const Size(360, 2400),
        );
        await tester.runAsync(
          () => ExpenseRepository(db, VehicleRepository(db)).add(
            ExpenseInput(
              vehicleId: cityId,
              occurredAt: DateTime.utc(2026, 12, 14, 9),
              category: ExpenseCategory.parking,
              amountMinor: 2500,
              currency: v.currency == 'USD' ? 'EUR' : 'USD',
            ),
          ),
        );
        await goRoute(tester, AppRoutes.reports);
        expect(find.text(f.money(4947500)), findsWidgets);
        expect(find.text(f.digits(l.excludedRecords(1))), findsOneWidget);
      });

      testWidgets('nothing logged: an empty state, no filters', (tester) async {
        await pumpAppWithData(tester, v.preferences, seed: Seed.vehicleOnly);
        await goRoute(tester, AppRoutes.reports);
        expect(find.text(l.reportsEmptyTitle), findsOneWidget);
        expect(find.text(f.digits(l.periodLast6Months)), findsNothing);
      });
    });
  }
}
