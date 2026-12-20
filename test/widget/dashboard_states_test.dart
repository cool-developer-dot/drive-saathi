import 'package:drive_saathi/app/routes.dart';
import 'package:drive_saathi/core/format/app_formatters.dart';
import 'package:drive_saathi/core/theme/tokens.dart';
import 'package:drive_saathi/core/widgets/count_up_text.dart';
import 'package:drive_saathi/data/db/app_database.dart';
import 'package:drive_saathi/data/repositories/fuel_log_repository.dart';
import 'package:drive_saathi/data/repositories/vehicle_repository.dart';
import 'package:drive_saathi/domain/country/currency.dart';
import 'package:drive_saathi/domain/enums.dart';
import 'package:drive_saathi/l10n/gen/app_localizations.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/app_pump.dart';
import '../helpers/sample_data.dart';

final _languages = [goldenVariants[0], goldenVariants[2], goldenVariants[3]];

Future<void> _fill(
  WidgetTester tester,
  AppDatabase db, {
  required bool full,
  required String currency,
}) async {
  await tester.runAsync(
    () => FuelLogRepository(db, VehicleRepository(db)).add(
      FuelLogInput(
        vehicleId: cityId,
        filledAt: DateTime.utc(2026, 12, 10, 9),
        odometerM: 42300 * 1000,
        fuelType: FuelType.petrol,
        quantityMilli: 30000,
        unitPriceMilli: 272890,
        totalMinor: 818700,
        currency: currency,
        isFullTank: full,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Duration _countUpDuration(WidgetTester tester) => tester
    .widget<TweenAnimationBuilder<double>>(
      find.descendant(
        of: find.byType(CountUpText),
        matching: find.byType(TweenAnimationBuilder<double>),
      ),
    )
    .duration;

/// Lets animations run again, as when reduce motion is off.
Future<void> _allowMotion(WidgetTester tester) async {
  tester.platformDispatcher.accessibilityFeaturesTestValue =
      const FakeAccessibilityFeatures();
  await tester.pump();
  await tester.pump(const Duration(seconds: 2));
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
      testWidgets('no logs: the first fill-up card, no numbers', (
        tester,
      ) async {
        await pumpAppWithData(tester, v.preferences, seed: Seed.vehicleOnly);
        expect(find.text(l.emptyDashboardTitle), findsOneWidget);
        expect(find.text(l.dashboardSpentThisMonth), findsNothing);
        expect(find.text(l.spendingTitle), findsNothing);
        expect(find.byType(BarChart), findsNothing);
      });

      testWidgets('one full fill-up: spend shown, mileage after the next', (
        tester,
      ) async {
        final db = await pumpAppWithData(
          tester,
          v.preferences,
          seed: Seed.vehicleOnly,
          size: const Size(360, 1200),
        );
        await _fill(tester, db, full: true, currency: v.currency);
        expect(find.text(l.emptyDashboardTitle), findsNothing);
        expect(find.text(f.money(818700)), findsWidgets);
        expect(find.text(l.dashboardMileageAfterNextFull), findsOneWidget);
        expect(find.text(l.valueUnknown), findsWidgets);
        // No last month to compare with.
        expect(find.textContaining('%'), findsNothing);
      });

      testWidgets('one part fill-up: mileage needs a full tank', (
        tester,
      ) async {
        final db = await pumpAppWithData(
          tester,
          v.preferences,
          seed: Seed.vehicleOnly,
          size: const Size(360, 1200),
        );
        await _fill(tester, db, full: false, currency: v.currency);
        expect(find.text(l.dashboardMileageNeedsFull), findsOneWidget);
      });
    });
  }

  group('reduce motion', () {
    final prefs = goldenVariants[0].preferences;

    testWidgets('dashboard: no count-up and no chart animation when on', (
      tester,
    ) async {
      await pumpAppWithData(
        tester,
        prefs,
        seed: Seed.logs,
        size: const Size(360, 1400),
      );
      expect(_countUpDuration(tester), Duration.zero);
      expect(
        tester.widget<BarChart>(find.byType(BarChart)).duration,
        Duration.zero,
      );

      await _allowMotion(tester);
      expect(_countUpDuration(tester), DsMotion.countUp);
      expect(
        tester.widget<BarChart>(find.byType(BarChart)).duration,
        DsMotion.slow,
      );
    });

    testWidgets('reports: no chart animation when on', (tester) async {
      await pumpAppWithData(
        tester,
        prefs,
        seed: Seed.logs,
        size: const Size(360, 2400),
      );
      await goRoute(tester, AppRoutes.reports);
      Iterable<Duration> durations() => [
        tester.widget<PieChart>(find.byType(PieChart)).duration,
        tester.widget<BarChart>(find.byType(BarChart).last).duration,
        for (final e in find.byType(LineChart).evaluate())
          (e.widget as LineChart).duration,
      ];
      expect(find.byType(LineChart), findsNWidgets(2));
      expect(durations(), everyElement(Duration.zero));

      await _allowMotion(tester);
      expect(durations(), everyElement(DsMotion.slow));
    });
  });
}
