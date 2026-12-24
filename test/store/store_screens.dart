/// Draws the app's real screens, with invented sample data, for the store
/// page. Not a test, so the test run leaves it out. Used by
/// `store/listing/make_pictures.py`:
///
///     flutter test --update-goldens test/store/store_screens.dart
library;

import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:drive_saathi/app/flavor.dart';
import 'package:drive_saathi/app/providers.dart';
import 'package:drive_saathi/app/routes.dart';
import 'package:drive_saathi/core/widgets/numeric_keypad.dart';
import 'package:drive_saathi/data/db/app_database.dart';
import 'package:drive_saathi/data/drive/drive_storage.dart';
import 'package:drive_saathi/data/repositories/expense_repository.dart';
import 'package:drive_saathi/data/repositories/fuel_log_repository.dart';
import 'package:drive_saathi/data/repositories/odometer_repository.dart';
import 'package:drive_saathi/data/repositories/service_repository.dart';
import 'package:drive_saathi/data/repositories/vehicle_repository.dart';
import 'package:drive_saathi/domain/enums.dart';
import 'package:drive_saathi/domain/preferences.dart';
import 'package:drive_saathi/domain/units.dart';
import 'package:drive_saathi/l10n/gen/app_localizations.dart';
import 'package:drive_saathi/platform/backup_platform.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/app_pump.dart';
import '../helpers/sample_data.dart';
import '../helpers/test_harness.dart';

/// What a sample driver in one place pays, in the money's main unit.
typedef _Place = ({
  String country,
  String currency,
  int priceMilli,
  int insurance,
  int tax,
  int service,
  int parking,
});

const _pakistan = (
  country: 'PK',
  currency: 'PKR',
  priceMilli: 268000,
  insurance: 14500,
  tax: 9800,
  service: 6500,
  parking: 300,
);
const _emirates = (
  country: 'AE',
  currency: 'AED',
  priceMilli: 2900,
  insurance: 620,
  tax: 350,
  service: 260,
  parking: 20,
);

const _languages = {
  'en': (car: 'My car', bike: 'My bike', place: _pakistan),
  'ur': (car: 'میری کار', bike: 'میری بائیک', place: _pakistan),
  'ar': (car: 'سيارتي', bike: 'دراجتي', place: _emirates),
};

Future<void> _seed(AppDatabase db, String car, String bike, _Place p) async {
  await addVehicle(
    db,
    id: cityId,
    name: car,
    type: VehicleType.car,
    fuel: FuelType.petrol,
    odometerKm: 37200,
    createdAt: DateTime.utc(2026, 7, 1, 12),
  );
  await addVehicle(
    db,
    id: bikeId,
    name: bike,
    type: VehicleType.bike,
    fuel: FuelType.petrol,
    odometerKm: 18100,
    createdAt: DateTime.utc(2026, 7, 2, 12),
    sortOrder: 1,
  );
  final vehicles = VehicleRepository(db);
  final fuel = FuelLogRepository(db, vehicles);
  Future<void> fill(String id, DateTime at, int km, int litres) => fuel.add(
    FuelLogInput(
      vehicleId: id,
      filledAt: at,
      odometerM: km * 1000,
      fuelType: FuelType.petrol,
      quantityMilli: litres * 1000,
      unitPriceMilli: p.priceMilli,
      totalMinor: litres * p.priceMilli ~/ 10,
      currency: p.currency,
      isFullTank: true,
    ),
  );
  // Two full tanks a month since July.
  const fills = [
    (7, 6, 37420, 32),
    (7, 22, 37860, 33),
    (8, 7, 38270, 31),
    (8, 24, 38720, 32),
    (9, 9, 39160, 33),
    (9, 26, 39600, 31),
    (10, 11, 40050, 32),
    (10, 28, 40480, 31),
    (11, 12, 40930, 31),
    (11, 27, 41390, 32),
    (12, 8, 41840, 30),
    (12, 18, 42270, 29),
  ];
  for (final (month, day, km, litres) in fills) {
    await fill(cityId, DateTime.utc(2026, month, day, 11), km, litres);
  }
  await fill(bikeId, DateTime.utc(2026, 12, 3, 10), 18320, 7);
  await fill(bikeId, DateTime.utc(2026, 12, 15, 10), 18640, 7);

  final expenses = ExpenseRepository(db, vehicles);
  Future<void> spend(int month, int day, ExpenseCategory what, int cost) =>
      expenses.add(
        ExpenseInput(
          vehicleId: cityId,
          occurredAt: DateTime.utc(2026, month, day, 11),
          category: what,
          amountMinor: cost * 100,
          currency: p.currency,
        ),
      );
  await spend(8, 14, ExpenseCategory.repair, p.service);
  await spend(9, 18, ExpenseCategory.tokenTax, p.tax);
  await spend(10, 5, ExpenseCategory.insurance, p.insurance);
  await spend(12, 12, ExpenseCategory.parking, p.parking);
  await ServiceRepository(db, vehicles).add(
    ServiceInput(
      vehicleId: cityId,
      performedAt: DateTime.utc(2026, 11, 20, 12),
      kind: ServiceKind.oilChange,
      odometerM: 41150 * 1000,
      costMinor: p.service * 100,
      currency: p.currency,
    ),
  );
  await OdometerRepository(db, vehicles).add(
    OdometerInput(
      vehicleId: cityId,
      readAt: DateTime.utc(2026, 12, 20, 12),
      odometerM: 42350 * 1000,
    ),
  );

  Future<void> remind(
    String id,
    ReminderKind kind, {
    DateTime? on,
    int? km,
    int? everyKm,
    int? lastKm,
  }) => db
      .into(db.reminders)
      .insert(
        RemindersCompanion.insert(
          vehicleId: id,
          kind: kind,
          dueAt: Value(on),
          dueOdometerM: Value(km == null ? null : km * 1000),
          repeatDistanceM: Value(everyKm == null ? null : everyKm * 1000),
          lastDoneOdometerM: Value(lastKm == null ? null : lastKm * 1000),
        ),
      );
  await remind(
    cityId,
    ReminderKind.oilChange,
    km: 42700,
    everyKm: 5000,
    lastKm: 37700,
  );
  await remind(cityId, ReminderKind.tokenTax, on: DateTime.utc(2027, 1, 2));
  await remind(cityId, ReminderKind.insurance, on: DateTime.utc(2027, 2, 14));
  await remind(bikeId, ReminderKind.oilChange, km: 19300, everyKm: 1000);
}

void main() {
  setUpAll(loadAppFonts);

  for (final MapEntry(key: language, value: sample) in _languages.entries) {
    Future<void> pump(
      WidgetTester tester, {
      bool dark = false,
      Directory? drive,
    }) async {
      await pumpAppWithData(
        tester,
        AppPreferences(
          languageCode: language,
          countryCode: sample.place.country,
          currencyCode: sample.place.currency,
          digitStyle: language == 'ar'
              ? DigitStyle.arabicIndic
              : DigitStyle.western,
          themeMode: dark ? ThemeMode.dark : ThemeMode.light,
        ),
        seed: Seed.none,
        fill: (db) => _seed(db, sample.car, sample.bike, sample.place),
        extra: [
          appFlavorProvider.overrideWithValue(AppFlavor.prod),
          offersDriveProvider.overrideWithValue(drive != null),
          if (drive != null) ...[
            backupPlatformProvider.overrideWithValue(FakeBackupPlatform(drive)),
            driveStorageProvider.overrideWithValue(
              TestDriveStorage(Directory('${drive.path}/drive'), isTest: false),
            ),
          ],
          // A usual phone, so the frosted bars show.
          glassEnabledProvider.overrideWithValue(true),
        ],
      );
      // Three pixels for each dp, as on a real phone.
      tester.view.physicalSize = const Size(360, 680) * 3;
      tester.view.devicePixelRatio = 3;
      await tester.pumpAndSettle();
    }

    Future<void> save(String name) => expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('../../build/store/${language}_$name.png'),
    );

    testWidgets('$language home', (tester) async {
      await pump(tester);
      await save('1_home');
    });
    testWidgets('$language fuel', (tester) async {
      await pump(tester);
      await pushRoute(tester, AppRoutes.addFuel);
      for (final digit in (language == 'ar' ? '٨٧' : '8040').split('')) {
        await tester.tap(
          find.descendant(
            of: find.byType(NumericKeypad),
            matching: find.text(digit),
          ),
        );
        await tester.pumpAndSettle();
      }
      await save('2_fuel');
    });
    testWidgets('$language reports', (tester) async {
      await pump(tester);
      await goRoute(tester, AppRoutes.reports);
      await save('3_reports');
    });
    testWidgets('$language reminders', (tester) async {
      await pump(tester);
      await goRoute(tester, AppRoutes.reminders);
      await save('4_reminders');
    });
    testWidgets('$language history', (tester) async {
      await pump(tester, dark: true);
      await goRoute(tester, AppRoutes.history);
      await save('5_history');
    });
    testWidgets('$language backup', (tester) async {
      await pump(tester);
      await pushRoute(tester, AppRoutes.backup);
      await save('6_backup');
    });
    testWidgets('$language Drive', (tester) async {
      final l = lookupAppLocalizations(Locale(language));
      final folder = Directory.systemTemp.createTempSync('store_screens');
      addTearDown(() => folder.deleteSync(recursive: true));
      await pump(tester, drive: folder);
      await pushRoute(tester, AppRoutes.backup);
      await tester.tap(find.text(l.actionDriveOn));
      await pumpUntilFound(tester, find.text(l.driveOn));
      ScaffoldMessenger.of(tester.element(find.text(l.driveOn)))
          .removeCurrentSnackBar();
      await tester.pumpAndSettle();
      await save('7_drive');
    });
  }
}
