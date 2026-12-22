import 'dart:io';
import 'dart:typed_data';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';

import '../../domain/preferences.dart';
import '../db/app_database.dart';
import '../db/tables.dart';
import '../repositories/history_repository.dart';
import 'backup_format.dart';

/// Every row of a database, as the app's own types.
class DatabaseContents {
  const DatabaseContents({
    required this.vehicles,
    required this.fuelLogs,
    required this.expenses,
    required this.serviceRecords,
    required this.odometerReadings,
    required this.reminders,
    required this.settings,
  });

  /// Reads everything. Naming each table and reading typed rows means only
  /// known tables, known columns and valid values ever come out.
  static Future<DatabaseContents> readFrom(AppDatabase db) async {
    Future<List<D>> all<T extends Table, D>(TableInfo<T, D> table) async {
      final rows = await db.select(table).get();
      for (final row in rows) {
        // The same checks an insert runs, such as the length of a name.
        table
            .validateIntegrity(row as Insertable<D>, isInserting: true)
            .throwIfInvalid(row);
      }
      return rows;
    }

    return DatabaseContents(
      vehicles: await all(db.vehicles),
      fuelLogs: await all(db.fuelLogs),
      expenses: await all(db.expenses),
      serviceRecords: await all(db.serviceRecords),
      odometerReadings: await all(db.odometerReadings),
      reminders: await all(db.reminders),
      settings: await all(db.appSettings),
    );
  }

  final List<Vehicle> vehicles;
  final List<FuelLog> fuelLogs;
  final List<Expense> expenses;
  final List<ServiceRecord> serviceRecords;
  final List<OdometerReading> odometerReadings;
  final List<Reminder> reminders;
  final List<AppSetting> settings;
}

/// What a backup file holds, for the driver to check before restoring.
class BackupSummary {
  const BackupSummary({
    required this.vehicleNames,
    required this.logCount,
    required this.reminderCount,
  });

  /// Counts what the driver sees: the same logs as History.
  static Future<BackupSummary> of(AppDatabase db) async {
    final history = await HistoryRepository(db).load();
    final live = {for (final v in history.vehicles) v.id};
    final reminders = await (db.select(
      db.reminders,
    )..where((r) => r.deletedAt.isNull())).get();
    return BackupSummary(
      vehicleNames: [for (final v in history.vehicles) v.name],
      logCount: history.entries.length,
      reminderCount: reminders.where((r) => live.contains(r.vehicleId)).length,
    );
  }

  final List<String> vehicleNames;
  final int logCount;
  final int reminderCount;

  bool get isEmpty => vehicleNames.isEmpty && logCount == 0;
}

/// Work on a database file beside the live one.
abstract final class BackupDatabase {
  /// Tables whose rows belong to a vehicle.
  static const _childTables = [
    'fuel_logs',
    'expenses',
    'service_records',
    'odometer_readings',
    'reminders',
  ];

  /// Copies the live database, whole, into the new file [path]. SQLite makes
  /// the copy from one moment in time, even while the app is saving.
  static Future<void> snapshot(AppDatabase live, String path) async {
    final file = File(path);
    if (file.existsSync()) file.deleteSync();
    try {
      await live.customStatement('VACUUM INTO ?', [path]);
      final written = file.openSync(mode: FileMode.append);
      try {
        written.flushSync();
      } finally {
        written.closeSync();
      }
    } on Object {
      if (file.existsSync()) file.deleteSync();
      rethrow;
    }
  }

  /// Leaves only what the driver can see in the copy at [path]: no deleted
  /// records, and no settings that belong to this phone. The final VACUUM
  /// rewrites the file, so no deleted text stays in its unused space.
  /// Returns the number of rows in each table.
  static Future<Map<String, int>> keepOnlyVisible(
    String path,
    int schemaVersion,
  ) => _open(path, schemaVersion, (db) async {
    const live = 'SELECT id FROM vehicles WHERE deleted_at IS NULL';
    for (final table in _childTables) {
      await db.customStatement(
        'DELETE FROM $table '
        'WHERE deleted_at IS NOT NULL OR vehicle_id NOT IN ($live)',
      );
    }
    await db.customStatement(
      'DELETE FROM vehicles WHERE deleted_at IS NOT NULL',
    );
    const keys = AppPreferences.storageKeys;
    await db.customStatement(
      'DELETE FROM app_settings WHERE setting_key NOT IN '
      '(${List.filled(keys.length, '?').join(', ')})',
      [...keys],
    );
    await db.customStatement(
      'DELETE FROM app_settings WHERE setting_key = ? '
      'AND setting_value NOT IN (SELECT id FROM vehicles)',
      [AppPreferences.activeVehicleKey],
    );
    await db.customStatement('VACUUM');
    return {
      for (final table in [..._childTables, 'vehicles', 'app_settings'])
        table: await _count(db, table),
    };
  });

  /// Checks the untrusted database at [path] before the app's own code opens
  /// it. Looks at the list of what it holds first, so that no trigger, view
  /// or virtual table from the file ever runs.
  static Future<void> check(
    String path,
    BackupManifest manifest,
    AppDatabase live,
  ) async {
    Never damaged(String detail) =>
        throw BackupException(BackupProblem.damagedRecords, detail);

    if (_userVersion(path) != manifest.schemaVersion) {
      damaged('schema version does not match');
    }
    final tables = {for (final t in live.allTables) t.actualTableName};
    final indexes = {
      for (final e in live.allSchemaEntities)
        if (e is Index) e.entityName,
    };

    await _open(path, manifest.schemaVersion, (db) async {
      final items = await db
          .customSelect('SELECT type, name, rootpage FROM sqlite_schema')
          .get();
      for (final item in items) {
        final name = item.read<String>('name');
        final known = switch (item.read<String>('type')) {
          'table' => tables.contains(name),
          'index' =>
            indexes.contains(name) || name.startsWith('sqlite_autoindex_'),
          _ => false,
        };
        // Virtual tables have no page of their own.
        if (!known || item.read<int>('rootpage') <= 0) {
          damaged('unexpected ${item.read<String>('type')}');
        }
      }

      final integrity = await db.customSelect('PRAGMA integrity_check').get();
      if (integrity.length != 1 || integrity.single.data.values.first != 'ok') {
        damaged('integrity check');
      }
      final broken = await db.customSelect('PRAGMA foreign_key_check').get();
      if (broken.isNotEmpty) damaged('foreign keys');

      final present = {
        for (final item in items)
          if (item.read<String>('type') == 'table') item.read<String>('name'),
      };
      if (!present.containsAll(manifest.records.keys) ||
          !manifest.records.keys.toSet().containsAll(present)) {
        damaged('tables do not match');
      }
      for (final MapEntry(key: table, value: count)
          in manifest.records.entries) {
        if (await _count(db, table) != count) damaged('count of $table');
      }
    });
  }

  /// Opens the file at [path] as an app database, which upgrades it through
  /// the normal migrations if it is from an older version.
  static AppDatabase openUpgraded(String path) => AppDatabase(
    NativeDatabase.createInBackground(File(path), setup: _distrust),
  );

  /// Checks that the upgraded database has every column the app knows. Drift
  /// would read a missing optional column, such as a note, as empty.
  static Future<void> checkColumns(AppDatabase db) async {
    for (final table in db.allTables) {
      final name = table.actualTableName;
      final present = {
        for (final row
            in await db.customSelect('PRAGMA table_info($name)').get())
          row.read<String>('name'),
      };
      if (!present.containsAll(table.columnsByName.keys)) {
        throw BackupException(BackupProblem.damagedRecords, 'columns of $name');
      }
    }
  }

  static Future<int> _count(GeneratedDatabase db, String table) async =>
      (await db.customSelect('SELECT COUNT(*) AS n FROM $table').getSingle())
          .read<int>('n');

  /// The schema version SQLite keeps in the file's header, or -1 when the
  /// file is not a database.
  static int _userVersion(String path) {
    const magic = 'SQLite format 3';
    final file = File(path).openSync();
    final Uint8List header;
    try {
      header = file.readSync(100);
    } finally {
      file.closeSync();
    }
    if (header.length < 100 ||
        String.fromCharCodes(header.take(magic.length)) != magic) {
      return -1;
    }
    return ByteData.sublistView(header).getUint32(60);
  }

  static Future<R> _open<R>(
    String path,
    int schemaVersion,
    Future<R> Function(GeneratedDatabase db) use,
  ) async {
    final db = _PlainDatabase(
      NativeDatabase.createInBackground(File(path), setup: _distrust),
      schemaVersion,
    );
    try {
      return await use(db);
    } finally {
      await db.close();
    }
  }
}

/// Functions with side effects may not run from inside the file.
void _distrust(dynamic db) =>
    // ignore: avoid_dynamic_calls
    db.execute('PRAGMA trusted_schema = OFF');

/// A database file opened without the app's tables or migrations.
class _PlainDatabase extends GeneratedDatabase {
  _PlainDatabase(super.executor, this.schemaVersion);

  @override
  final int schemaVersion;

  @override
  Iterable<TableInfo<Table, Object?>> get allTables => const [];

  @override
  MigrationStrategy get migration =>
      MigrationStrategy(onCreate: (_) async {}, onUpgrade: (_, _, _) async {});
}

/// Replaces rows in the live database. Call inside a transaction.
extension ReplaceContents on AppDatabase {
  Future<void> replaceRecords(DatabaseContents from) async {
    // Rows that point at a vehicle go first and come back last.
    await delete(reminders).go();
    await delete(odometerReadings).go();
    await delete(serviceRecords).go();
    await delete(expenses).go();
    await delete(fuelLogs).go();
    await delete(vehicles).go();

    await batch(
      (b) => b
        ..insertAll(vehicles, from.vehicles)
        ..insertAll(fuelLogs, from.fuelLogs)
        ..insertAll(expenses, from.expenses)
        ..insertAll(serviceRecords, from.serviceRecords)
        ..insertAll(odometerReadings, from.odometerReadings)
        ..insertAll(reminders, from.reminders),
    );

    // Count before committing: all of it, or none of it.
    final expected = {
      vehicles.actualTableName: from.vehicles.length,
      fuelLogs.actualTableName: from.fuelLogs.length,
      expenses.actualTableName: from.expenses.length,
      serviceRecords.actualTableName: from.serviceRecords.length,
      odometerReadings.actualTableName: from.odometerReadings.length,
      reminders.actualTableName: from.reminders.length,
    };
    for (final MapEntry(key: table, value: count) in expected.entries) {
      if (await BackupDatabase._count(this, table) != count) {
        throw StateError('$table: not every row was copied');
      }
    }
  }
}

/// True for tables that carry [SyncColumns]; kept here so a new table is
/// noticed by the test that compares it with the lists above.
Set<String> syncedTableNames(AppDatabase db) => {
  for (final table in db.allTables)
    if (table is SyncColumns) table.actualTableName,
};
