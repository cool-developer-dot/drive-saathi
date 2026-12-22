import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:drive_saathi/data/alerts/alert_service.dart';
import 'package:drive_saathi/data/backup/backup_service.dart';
import 'package:drive_saathi/data/db/app_database.dart';
import 'package:drive_saathi/data/repositories/reminder_repository.dart';
import 'package:drive_saathi/data/repositories/settings_store.dart';
import 'package:drive_saathi/data/repositories/vehicle_repository.dart';
import 'package:drive_saathi/domain/enums.dart';
import 'package:drive_saathi/domain/preferences.dart';
import 'package:drive_saathi/domain/units.dart';

import 'numbers_fixture.dart';

/// Text that only deleted records hold. None of it may be in a backup.
const deletedTexts = [
  'SECRET-VEHICLE',
  'SECRET-PLATE',
  'SECRET-FUEL',
  'SECRET-EXPENSE',
  'SECRET-SERVICE',
  'SECRET-ODOMETER',
  'SECRET-REMINDER',
  'SECRET-OF-SOLD-CAR',
];

/// The settings a driver chose; every one goes into a backup.
const fixturePreferences = AppPreferences(
  languageCode: 'ur',
  countryCode: 'PK',
  currencyCode: 'PKR',
  distanceUnit: DistanceUnit.km,
  efficiencyUnit: EfficiencyUnit.litresPer100Km,
  digitStyle: DigitStyle.arabicIndic,
  onboardingDone: true,
  activeVehicleId: 'V2',
);

/// The Week 3 numbers fixture, plus what it lacks: reminders of every kind,
/// notes in three scripts, a plate, settings, and a deleted record in every
/// table (one of them a whole sold car with its logs).
Future<Map<String, String>> saveFullFixture(AppDatabase db) async {
  final idOf = <String, String>{};
  await saveNumbersFixture(db, idOf);
  final at = DateTime.utc(2026, 12, 5, 9);

  await (db.update(db.vehicles)..where((v) => v.id.equals('V1'))).write(
    const VehiclesCompanion(
      name: Value('Toyota Corolla'),
      plate: Value('LEA-1234'),
    ),
  );
  await (db.update(db.vehicles)..where((v) => v.id.equals('V2'))).write(
    const VehiclesCompanion(name: Value('ہونڈا 125')),
  );
  await db
      .update(db.fuelLogs)
      .write(const FuelLogsCompanion(note: Value('Shell, "full" tank; 100%')));
  await db
      .update(db.expenses)
      .write(const ExpensesCompanion(note: Value('پارکنگ')));
  await db
      .update(db.serviceRecords)
      .write(const ServiceRecordsCompanion(note: Value('زيت المحرك')));
  await db
      .update(db.odometerReadings)
      .write(const OdometerReadingsCompanion(note: Value('خانہ\nline 2')));

  final reminders = ReminderRepository(db);
  await reminders.add(
    ReminderInput(
      vehicleId: 'V1',
      kind: ReminderKind.insurance,
      dueDate: DateTime.utc(2027, 1, 10),
      repeatDays: 365,
    ),
  );
  await reminders.add(
    const ReminderInput(
      vehicleId: 'V2',
      kind: ReminderKind.oilChange,
      dueOdometerM: 90000 * 1000,
      repeatDistanceM: 2000 * 1000,
    ),
  );
  final wash = await reminders.add(
    ReminderInput(
      vehicleId: 'V1',
      kind: ReminderKind.custom,
      customTitle: 'گاڑی دھونا',
      dueDate: DateTime.utc(2027, 2, 1),
      isEnabled: false,
    ),
  );
  await (db.update(db.reminders)..where((r) => r.id.equals(wash))).write(
    RemindersCompanion(
      lastDoneAt: Value(at),
      lastDoneOdometerM: const Value(51000 * 1000),
    ),
  );

  // One deleted record in every table, each with its own text.
  final sold = await VehicleRepository(db).add(
    const VehicleInput(
      name: 'SECRET-VEHICLE',
      type: VehicleType.car,
      primaryFuel: FuelType.cng,
      plate: 'SECRET-PLATE',
    ),
    odometerM: 1000,
  );
  final gone = Value(at);
  FuelLogsCompanion fill(String vehicle, String note, {bool deleted = true}) =>
      FuelLogsCompanion.insert(
        vehicleId: vehicle,
        filledAt: at,
        odometerM: 2000,
        fuelType: FuelType.cng,
        quantityMilli: 1000,
        unitPriceMilli: 1000,
        totalMinor: 100,
        currency: 'PKR',
        note: Value(note),
        deletedAt: deleted ? gone : const Value.absent(),
      );
  await db.batch(
    (b) => b
      ..insert(db.fuelLogs, fill('V1', 'SECRET-FUEL'))
      ..insert(
        db.expenses,
        ExpensesCompanion.insert(
          vehicleId: 'V1',
          occurredAt: at,
          category: ExpenseCategory.parking,
          amountMinor: 100,
          currency: 'PKR',
          note: const Value('SECRET-EXPENSE'),
          deletedAt: gone,
        ),
      )
      ..insert(
        db.serviceRecords,
        ServiceRecordsCompanion.insert(
          vehicleId: 'V1',
          performedAt: at,
          kind: ServiceKind.oilChange,
          note: const Value('SECRET-SERVICE'),
          deletedAt: gone,
        ),
      )
      ..insert(
        db.odometerReadings,
        OdometerReadingsCompanion.insert(
          vehicleId: 'V1',
          readAt: at,
          odometerM: 1,
          note: const Value('SECRET-ODOMETER'),
          deletedAt: gone,
        ),
      )
      ..insert(
        db.reminders,
        RemindersCompanion.insert(
          vehicleId: 'V1',
          kind: ReminderKind.custom,
          customTitle: const Value('SECRET-REMINDER'),
          deletedAt: gone,
        ),
      ),
  );
  await VehicleRepository(db).delete(sold);
  // Not marked as deleted, but its car is, so the driver cannot see it.
  await db
      .into(db.fuelLogs)
      .insert(fill(sold, 'SECRET-OF-SOLD-CAR', deleted: false));

  await DriftSettingsStore(db).writeAll({
    ...fixturePreferences.toMap(),
    // Belong to this phone, so they stay out of a backup.
    AlertKeys.asked: 'true',
    AlertKeys.kmAlerted: '{"x":1}',
    AlertKeys.devAlertTime: '09:30',
  });
  return idOf;
}

/// A database in a real file, as on a phone.
AppDatabase fileDatabase(String path) {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  return AppDatabase(
    DatabaseConnection(
      NativeDatabase(
        File(path),
        setup: (db) => db.execute('PRAGMA busy_timeout = 5000'),
      ),
      closeStreamsSynchronously: true,
    ),
  );
}

/// Every row of every table exactly as stored, in a fixed order.
Future<Map<String, List<Map<String, Object?>>>> dumpAll(
  AppDatabase db,
) async => {
  for (final table in db.allTables)
    table.actualTableName: [
      for (final row
          in await db
              .customSelect('SELECT * FROM ${table.actualTableName} ORDER BY 1')
              .get())
        row.data,
    ],
};

/// What of [dump] the driver can see: live records of live vehicles, and
/// the chosen settings.
Map<String, List<Map<String, Object?>>> visible(
  Map<String, List<Map<String, Object?>>> dump,
) {
  final live = {
    for (final v in dump['vehicles']!)
      if (v['deleted_at'] == null) v['id'],
  };
  return {
    for (final MapEntry(key: table, value: rows) in dump.entries)
      table: [
        for (final row in rows)
          if (switch (table) {
            'app_settings' => AppPreferences.storageKeys.contains(
              row['setting_key'],
            ),
            'vehicles' => row['deleted_at'] == null,
            _ => row['deleted_at'] == null && live.contains(row['vehicle_id']),
          })
            row,
      ],
  };
}

/// A backup service on [db] with its folders under [root].
BackupService backupServiceFor(
  AppDatabase db,
  Directory root, {
  DateTime Function()? clock,
}) => BackupService(
  db: db,
  folders: () async => BackupFolders(
    temporary: '${root.path}/cache',
    private: '${root.path}/private',
  ),
  clock: clock ?? () => DateTime(2026, 12, 21, 10),
);

/// Whether [bytes] hold [text] in UTF-8 or UTF-16.
bool holdsText(Uint8List bytes, String text) {
  bool find(List<int> what) {
    for (var i = 0; i + what.length <= bytes.length; i++) {
      var j = 0;
      while (j < what.length && bytes[i + j] == what[j]) {
        j++;
      }
      if (j == what.length) return true;
    }
    return false;
  }

  return find(text.codeUnits) ||
      find([
        for (final unit in text.codeUnits) ...[unit, 0],
      ]);
}
