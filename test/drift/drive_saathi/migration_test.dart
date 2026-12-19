import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:drive_saathi/data/db/app_database.dart';
import 'package:drive_saathi/data/repositories/vehicle_repository.dart';
import 'package:flutter_test/flutter_test.dart';

import 'generated/schema.dart';
import 'generated/schema_v1.dart' as v1;
import 'generated/schema_v2.dart' as v2;
import 'generated/schema_v3.dart' as v3;

/// Schema v1 is the first schema users got. Every later version is tested
/// from it, so user data survives app updates.
///
/// After changing a table: bump `schemaVersion`, write the migration step,
/// then run `dart run drift_dev make-migrations` to snapshot the new version
/// and its test helpers in generated/, and add a test here.
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late SchemaVerifier verifier;

  setUpAll(() => verifier = SchemaVerifier(GeneratedHelper()));

  test('the app is on schema v3', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    expect(db.schemaVersion, 3);
  });

  test('a fresh install creates exactly schema v3', () async {
    final schema = await verifier.schemaAt(3);
    final db = AppDatabase(schema.newConnection());
    addTearDown(db.close);
    await verifier.migrateAndValidate(db, 3);
  });

  for (final from in [1, 2]) {
    test('upgrading from v$from gives exactly schema v3', () async {
      final schema = await verifier.schemaAt(from);
      final db = AppDatabase(schema.newConnection());
      addTearDown(db.close);
      await verifier.migrateAndValidate(db, 3);
    });
  }

  test('every v1 row survives the updates to v3', () async {
    await verifier.testWithDataIntegrity(
      oldVersion: 1,
      newVersion: 3,
      createOld: v1.DatabaseAtV1.new,
      createNew: v3.DatabaseAtV3.new,
      openTestedDatabase: AppDatabase.new,
      createItems: (batch, oldDb) {
        batch
          ..insertAll(oldDb.vehicles, _V1.vehicles)
          ..insertAll(oldDb.fuelLogs, _V1.fuelLogs)
          ..insertAll(oldDb.expenses, _V1.expenses)
          ..insertAll(oldDb.serviceRecords, _V1.services)
          ..insertAll(oldDb.reminders, _V1.reminders)
          ..insertAll(oldDb.appSettings, _V1.settings);
      },
      validateItems: (newDb) async {
        Future<List<Map<String, dynamic>>> rowsOf(
          TableInfo<Table, DataClass> table,
        ) async => [
          for (final row in await newDb.select(table).get()) row.toJson(),
        ];
        List<Map<String, dynamic>> json(List<DataClass> rows) => [
          for (final row in rows) row.toJson(),
        ];

        expect(
          await rowsOf(newDb.vehicles),
          unorderedEquals(json(_V1.vehicles)),
        );
        expect(
          await rowsOf(newDb.fuelLogs),
          unorderedEquals(json(_V1.fuelLogs)),
        );
        expect(
          await rowsOf(newDb.expenses),
          unorderedEquals(json(_V1.expenses)),
        );
        expect(
          await rowsOf(newDb.serviceRecords),
          unorderedEquals(json(_V1.services)),
        );
        // v3 adds when a reminder was last done; old reminders never were.
        expect(
          await rowsOf(newDb.reminders),
          unorderedEquals([
            for (final row in json(_V1.reminders))
              {...row, 'lastDoneAt': null, 'lastDoneOdometerM': null},
          ]),
        );
        expect(
          await rowsOf(newDb.appSettings),
          unorderedEquals(json(_V1.settings)),
        );

        // Each vehicle gets a starting reading with the odometer it had,
        // dated when it was added and deleted along with it.
        final readings = await newDb.select(newDb.odometerReadings).get();
        expect(readings, hasLength(_V1.vehicles.length));
        for (final vehicle in _V1.vehicles) {
          final reading = readings.singleWhere(
            (r) => r.vehicleId == vehicle.id,
          );
          expect(reading.odometerM, vehicle.odometerM);
          expect(reading.readAt, vehicle.createdAt);
          expect(reading.deletedAt, vehicle.deletedAt);
          expect(reading.note, isNull);
          expect(reading.meterReset, 0);
        }
        expect(readings.map((r) => r.id).toSet(), hasLength(readings.length));
      },
    );
  });

  test('every v2 reminder survives the update to v3', () async {
    await verifier.testWithDataIntegrity(
      oldVersion: 2,
      newVersion: 3,
      createOld: v2.DatabaseAtV2.new,
      createNew: v3.DatabaseAtV3.new,
      openTestedDatabase: AppDatabase.new,
      createItems: (batch, oldDb) {
        batch
          ..insertAll(oldDb.vehicles, [
            for (final v in _V1.vehicles) v2.VehiclesData.fromJson(v.toJson()),
          ])
          ..insertAll(oldDb.reminders, [
            for (final r in _V1.reminders)
              v2.RemindersData.fromJson(r.toJson()),
          ]);
      },
      validateItems: (newDb) async {
        final rows = await newDb.select(newDb.reminders).get();
        expect(
          [for (final row in rows) row.toJson()],
          unorderedEquals([
            for (final r in _V1.reminders)
              {...r.toJson(), 'lastDoneAt': null, 'lastDoneOdometerM': null},
          ]),
        );
      },
    );
  });

  test('after the update, odometers still match the logs', () async {
    final schema = await verifier.schemaAt(1);
    final oldDb = v1.DatabaseAtV1(schema.newConnection());
    await oldDb.batch((batch) {
      batch
        ..insertAll(oldDb.vehicles, _V1.vehicles)
        ..insertAll(oldDb.fuelLogs, _V1.fuelLogs);
    });
    await oldDb.close();

    final db = AppDatabase(schema.newConnection());
    addTearDown(db.close);
    final vehicles = VehicleRepository(db);
    for (final id in ['v-city', 'v-bike']) {
      await vehicles.refreshOdometer(id);
    }
    expect((await vehicles.findById('v-city'))!.odometerM, 42500 * 1000);
    expect((await vehicles.findById('v-bike'))!.odometerM, 0);
  });
}

/// Sample data covering every v1 table and the values most likely to be
/// mangled: nulls, a deleted row, booleans, enum names and Urdu text.
abstract final class _V1 {
  static const vehicles = [
    v1.VehiclesData(
      id: 'v-city',
      createdAt: '2026-12-01T08:00:00.000Z',
      updatedAt: '2026-12-21T10:00:00.000Z',
      name: 'Honda City',
      type: 'car',
      plate: 'LEA-1234',
      primaryFuel: 'petrol',
      odometerM: 42500 * 1000,
      sortOrder: 0,
    ),
    v1.VehiclesData(
      id: 'v-bike',
      createdAt: '2026-12-02T08:00:00.000Z',
      updatedAt: '2026-12-02T08:00:00.000Z',
      name: 'ہونڈا 125',
      type: 'bike',
      primaryFuel: 'petrol',
      odometerM: 0,
      sortOrder: 1,
    ),
    v1.VehiclesData(
      id: 'v-old',
      createdAt: '2026-11-01T08:00:00.000Z',
      updatedAt: '2026-12-05T08:00:00.000Z',
      deletedAt: '2026-12-05T08:00:00.000Z',
      name: 'Old Mehran',
      type: 'car',
      primaryFuel: 'cng',
      odometerM: 150000 * 1000,
      sortOrder: 2,
    ),
  ];

  static const fuelLogs = [
    v1.FuelLogsData(
      id: 'f-1',
      createdAt: '2026-12-10T09:00:00.000Z',
      updatedAt: '2026-12-10T09:00:00.000Z',
      vehicleId: 'v-city',
      filledAt: '2026-12-10T09:00:00.000Z',
      odometerM: 42100 * 1000,
      fuelType: 'petrol',
      quantityMilli: 30500,
      unitPriceMilli: 272890,
      totalMinor: 832315,
      currency: 'PKR',
      isFullTank: 1,
      missedPrevious: 0,
    ),
    v1.FuelLogsData(
      id: 'f-2',
      createdAt: '2026-12-21T10:00:00.000Z',
      updatedAt: '2026-12-21T10:00:00.000Z',
      vehicleId: 'v-city',
      filledAt: '2026-12-21T10:00:00.000Z',
      odometerM: 42500 * 1000,
      fuelType: 'petrol',
      quantityMilli: 12000,
      unitPriceMilli: 270000,
      totalMinor: 324000,
      currency: 'PKR',
      isFullTank: 0,
      missedPrevious: 1,
      note: 'آدھی ٹینکی',
    ),
    v1.FuelLogsData(
      id: 'f-3',
      createdAt: '2026-11-20T09:00:00.000Z',
      updatedAt: '2026-12-05T08:00:00.000Z',
      deletedAt: '2026-12-05T08:00:00.000Z',
      vehicleId: 'v-old',
      filledAt: '2026-11-20T09:00:00.000Z',
      odometerM: 150000 * 1000,
      fuelType: 'cng',
      quantityMilli: 8500,
      unitPriceMilli: 220000,
      totalMinor: 187000,
      currency: 'PKR',
      isFullTank: 1,
      missedPrevious: 0,
    ),
  ];

  static const expenses = [
    v1.ExpensesData(
      id: 'e-1',
      createdAt: '2026-12-12T09:00:00.000Z',
      updatedAt: '2026-12-12T09:00:00.000Z',
      vehicleId: 'v-city',
      occurredAt: '2026-12-12T09:00:00.000Z',
      category: 'tokenTax',
      amountMinor: 1050000,
      currency: 'PKR',
    ),
    v1.ExpensesData(
      id: 'e-2',
      createdAt: '2026-12-15T09:00:00.000Z',
      updatedAt: '2026-12-15T09:00:00.000Z',
      vehicleId: 'v-city',
      occurredAt: '2026-12-15T09:00:00.000Z',
      category: 'challan',
      amountMinor: 50000,
      currency: 'PKR',
      odometerM: 42300 * 1000,
      note: 'Signal',
    ),
  ];

  static const services = [
    v1.ServiceRecordsData(
      id: 's-1',
      createdAt: '2026-12-14T09:00:00.000Z',
      updatedAt: '2026-12-14T09:00:00.000Z',
      vehicleId: 'v-city',
      performedAt: '2026-12-14T09:00:00.000Z',
      kind: 'oilChange',
      odometerM: 42200 * 1000,
      costMinor: 650000,
      currency: 'PKR',
    ),
    v1.ServiceRecordsData(
      id: 's-2',
      createdAt: '2026-12-16T09:00:00.000Z',
      updatedAt: '2026-12-16T09:00:00.000Z',
      vehicleId: 'v-bike',
      performedAt: '2026-12-16T09:00:00.000Z',
      kind: 'tyres',
    ),
  ];

  static const reminders = [
    v1.RemindersData(
      id: 'r-1',
      createdAt: '2026-12-01T08:00:00.000Z',
      updatedAt: '2026-12-01T08:00:00.000Z',
      vehicleId: 'v-city',
      kind: 'oilChange',
      dueOdometerM: 47000 * 1000,
      repeatDistanceM: 5000 * 1000,
      isEnabled: 1,
    ),
    v1.RemindersData(
      id: 'r-2',
      createdAt: '2026-12-01T08:00:00.000Z',
      updatedAt: '2026-12-01T08:00:00.000Z',
      vehicleId: 'v-city',
      kind: 'custom',
      customTitle: 'Car wash',
      dueAt: '2027-01-15T00:00:00.000Z',
      repeatDays: 30,
      isEnabled: 0,
    ),
  ];

  static const settings = [
    v1.AppSettingsData(
      settingKey: 'languageCode',
      settingValue: 'ur',
      updatedAt: '2026-12-01T08:00:00.000Z',
    ),
    v1.AppSettingsData(
      settingKey: 'activeVehicleId',
      settingValue: 'v-city',
      updatedAt: '2026-12-01T08:00:00.000Z',
    ),
  ];
}
