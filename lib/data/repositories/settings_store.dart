import 'package:drift/drift.dart';

import '../db/app_database.dart';

/// Reads and writes preference key-value pairs.
abstract interface class SettingsStore {
  Future<Map<String, String>> readAll();

  Future<void> writeAll(Map<String, String> values);
}

class DriftSettingsStore implements SettingsStore {
  DriftSettingsStore(this._db);

  final AppDatabase _db;

  @override
  Future<Map<String, String>> readAll() async {
    final rows = await _db.select(_db.appSettings).get();
    return {for (final row in rows) row.settingKey: row.settingValue};
  }

  @override
  Future<void> writeAll(Map<String, String> values) {
    final now = DateTime.now().toUtc();
    return _db.batch((batch) {
      batch.insertAllOnConflictUpdate(_db.appSettings, [
        for (final entry in values.entries)
          AppSettingsCompanion.insert(
            settingKey: entry.key,
            settingValue: entry.value,
            updatedAt: Value(now),
          ),
      ]);
    });
  }
}

/// In-memory store for tests and previews.
class MemorySettingsStore implements SettingsStore {
  MemorySettingsStore([Map<String, String>? initial]) : _values = {...?initial};

  final Map<String, String> _values;

  @override
  Future<Map<String, String>> readAll() async => Map.of(_values);

  @override
  Future<void> writeAll(Map<String, String> values) async =>
      _values.addAll(values);
}
