import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import '../../domain/enums.dart';
import 'app_database.steps.dart';
import 'tables.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [
    Vehicles,
    FuelLogs,
    Expenses,
    ServiceRecords,
    Reminders,
    AppSettings,
    OdometerReadings,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
    : super(
        executor ??
            driftDatabase(
              name: 'drive_saathi',
              native: DriftNativeOptions(
                // The daily reminder check opens its own connection; wait
                // for the app's writes instead of failing at once.
                setup: (db) => db.execute('PRAGMA busy_timeout = 5000'),
              ),
            ),
      );

  /// Bump this and add a step in [migration] for every schema change, then run
  /// `dart run drift_dev make-migrations` to export the schema and tests.
  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    onUpgrade: stepByStep(
      from1To2: (m, schema) async {
        await m.createTable(schema.odometerReadings);
        await m.createIndex(schema.odometerReadingsVehicleRead);
        await _addStartingReadings();
      },
      from2To3: (m, schema) async {
        await m.addColumn(schema.reminders, schema.reminders.lastDoneAt);
        await m.addColumn(schema.reminders, schema.reminders.lastDoneOdometerM);
      },
    ),
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

  /// v1 had no readings table. Each vehicle gets one reading dated when it
  /// was added, holding the odometer it has now, so nothing a driver sees
  /// changes. A deleted vehicle's reading is deleted at the same moment, so
  /// it comes back if the vehicle does.
  ///
  /// Uses plain SQL on purpose: a migration must keep working after the
  /// table classes change in later versions.
  Future<void> _addStartingReadings() async {
    final vehicles = await customSelect(
      'SELECT id, created_at, deleted_at, odometer_m FROM vehicles',
    ).get();
    final now = Variable<DateTime>(DateTime.now().toUtc());
    for (final row in vehicles) {
      await customInsert(
        'INSERT INTO odometer_readings (id, created_at, updated_at, '
        'deleted_at, vehicle_id, read_at, odometer_m) '
        'VALUES (?, ?, ?, ?, ?, ?, ?)',
        variables: [
          Variable<String>(rowIdGenerator.v4()),
          now,
          now,
          Variable<String>(row.readNullable<String>('deleted_at')),
          Variable<String>(row.read<String>('id')),
          Variable<String>(row.read<String>('created_at')),
          Variable<int>(row.read<int>('odometer_m')),
        ],
      );
    }
  }
}
