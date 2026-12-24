import 'package:drift/native.dart';
import 'package:drive_saathi/data/db/app_database.dart';
import 'package:drive_saathi/data/repositories/fuel_log_repository.dart';
import 'package:drive_saathi/data/repositories/onboarding_service.dart';
import 'package:drive_saathi/data/repositories/settings_store.dart';
import 'package:drive_saathi/data/repositories/vehicle_repository.dart';
import 'package:drive_saathi/domain/enums.dart';
import 'package:drive_saathi/domain/preferences.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  late MemorySettingsStore store;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    store = MemorySettingsStore();
  });

  tearDown(() => db.close());

  Future<AppPreferences> onboard({bool reminders = true}) {
    return OnboardingService(db, store, VehicleRepository(db)).complete(
      OnboardingResult(
        preferences: const AppPreferences(
          languageCode: 'ur',
          countryCode: 'PK',
          currencyCode: 'PKR',
        ),
        vehicleName: 'Honda City',
        vehicleType: VehicleType.car,
        fuelType: FuelType.petrol,
        odometerM: 42000 * 1000,
        plate: 'LEA-1234',
        annualTax: ReminderKind.tokenTax,
        addSuggestedReminders: reminders,
      ),
    );
  }

  test(
    'onboarding saves the vehicle, reminders and settings together',
    () async {
      final prefs = await onboard();

      expect(prefs.onboardingDone, isTrue);
      final vehicles = await db.select(db.vehicles).get();
      expect(vehicles, hasLength(1));
      expect(vehicles.single.id, prefs.activeVehicleId);
      expect(vehicles.single.odometerM, 42000 * 1000);
      final readings = await db.select(db.odometerReadings).get();
      expect(readings.single.odometerM, 42000 * 1000);

      final reminders = await db.select(db.reminders).get();
      expect(
        reminders.map((r) => r.kind),
        unorderedEquals([
          ReminderKind.oilChange,
          ReminderKind.insurance,
          ReminderKind.tokenTax,
        ]),
      );
      final oil = reminders.firstWhere((r) => r.kind == ReminderKind.oilChange);
      expect(oil.dueOdometerM, (42000 + 5000) * 1000);

      final saved = AppPreferences.fromMap(await store.readAll());
      expect(saved.onboardingDone, isTrue);
      expect(saved.languageCode, 'ur');
      expect(saved.activeVehicleId, prefs.activeVehicleId);
    },
  );

  test('reminders are optional', () async {
    await onboard(reminders: false);
    expect(await db.select(db.reminders).get(), isEmpty);
  });

  test('a fill-up moves the odometer forward, never back', () async {
    final prefs = await onboard();
    final vehicleId = prefs.activeVehicleId!;
    final vehicles = VehicleRepository(db);
    final logs = FuelLogRepository(db, vehicles);

    FuelLogInput fill(int odometerKm, int priceMilli) => FuelLogInput(
      vehicleId: vehicleId,
      filledAt: DateTime.utc(2026, 12, 21),
      odometerM: odometerKm * 1000,
      fuelType: FuelType.petrol,
      quantityMilli: 30500,
      unitPriceMilli: priceMilli,
      totalMinor: 832000,
      currency: 'PKR',
      isFullTank: true,
    );

    await logs.add(fill(42500, 272890));
    expect((await vehicles.findById(vehicleId))!.odometerM, 42500 * 1000);

    await logs.add(fill(42100, 270000));
    expect((await vehicles.findById(vehicleId))!.odometerM, 42500 * 1000);

    expect(await logs.lastPrice(FuelType.petrol, 'PKR'), isNotNull);
    expect(await logs.lastPrice(FuelType.diesel, 'PKR'), isNull);
    // A price in another currency is no help.
    expect(await logs.lastPrice(FuelType.petrol, 'AED'), isNull);
  });

  test('foreign keys are enforced', () async {
    await expectLater(
      db
          .into(db.fuelLogs)
          .insert(
            FuelLogsCompanion.insert(
              vehicleId: 'missing',
              filledAt: DateTime.utc(2026, 12, 21),
              odometerM: 0,
              fuelType: FuelType.petrol,
              quantityMilli: 1000,
              unitPriceMilli: 1000,
              totalMinor: 100,
              currency: 'PKR',
            ),
          ),
      throwsA(isA<SqliteException>()),
    );
  });
}
