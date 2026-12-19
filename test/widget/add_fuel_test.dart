import 'package:drive_saathi/app/app.dart';
import 'package:drive_saathi/app/providers.dart';
import 'package:drive_saathi/app/routes.dart';
import 'package:drive_saathi/data/db/app_database.dart';
import 'package:drive_saathi/data/repositories/fuel_log_repository.dart';
import 'package:drive_saathi/domain/enums.dart';
import 'package:drive_saathi/domain/preferences.dart';
import 'package:drive_saathi/features/dashboard/dashboard_screen.dart';
import 'package:drive_saathi/l10n/gen/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/test_harness.dart';

class _RecordingFuelLogs implements FuelLogRepository {
  final saved = <FuelLogInput>[];

  @override
  Future<String> add(FuelLogInput log, {bool meterReset = false}) async {
    saved.add(log);
    return 'log-${saved.length}';
  }

  @override
  Future<int?> lastUnitPriceMilli(FuelType fuelType) async => 272890;

  @override
  Stream<List<FuelLog>> watchForVehicle(String vehicleId) =>
      const Stream.empty();

  // Add fuel never edits or deletes, so the rest may stay unimplemented.
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  final en = lookupAppLocalizations(const Locale('en'));

  Future<_RecordingFuelLogs> openAddFuel(WidgetTester tester) async {
    tester.view.physicalSize = const Size(720, 1600);
    tester.view.devicePixelRatio = 2;
    // The cursor blinks forever; reduce motion stops it so frames settle.
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);

    final logs = _RecordingFuelLogs();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...testOverrides(
            preferences: AppPreferences(
              languageCode: 'en',
              countryCode: 'PK',
              currencyCode: 'PKR',
              onboardingDone: true,
              activeVehicleId: testVehicle.id,
            ),
          ),
          fuelLogRepositoryProvider.overrideWithValue(logs),
        ],
        child: const DriveSaathiApp(),
      ),
    );
    await tester.pumpAndSettle();
    GoRouter.of(tester.element(find.byType(DashboardScreen)))
        .push(AppRoutes.addFuel);
    await tester.pumpAndSettle();
    return logs;
  }

  Future<void> typeKeys(WidgetTester tester, String keys) async {
    for (final key in keys.split('')) {
      await tester.tap(find.text(key).last);
      await tester.pump();
    }
  }

  testWidgets('typing the amount works out litres and saves the fill-up', (
    tester,
  ) async {
    final logs = await openAddFuel(tester);

    // Price is pre-filled from the last fill-up.
    expect(find.text('272.89'), findsOneWidget);

    await typeKeys(tester, '5000');
    expect(find.text('5,000'), findsOneWidget);
    expect(find.text('18.32'), findsOneWidget);
    expect(find.text(en.calculatedLabel), findsOneWidget);

    await tester.tap(find.text(en.actionSave));
    await tester.pumpAndSettle();

    expect(logs.saved, hasLength(1));
    final log = logs.saved.single;
    expect(log.vehicleId, testVehicle.id);
    expect(log.totalMinor, 500000);
    expect(log.unitPriceMilli, 272890);
    expect(log.quantityMilli, 18320);
    expect(log.odometerM, testVehicle.odometerM);
    expect(log.currency, 'PKR');
    expect(log.isFullTank, isTrue);
    expect(log.filledAt, testNow);

    // Back on the dashboard with a confirmation.
    expect(find.byType(DashboardScreen), findsOneWidget);
    expect(find.text(en.fuelSaved), findsOneWidget);
  });

  testWidgets('saving without an amount explains what is missing', (
    tester,
  ) async {
    final logs = await openAddFuel(tester);
    await tester.tap(find.text(en.actionSave));
    await tester.pump();
    expect(find.text(en.amountRequired), findsOneWidget);
    expect(logs.saved, isEmpty);
  });
}
