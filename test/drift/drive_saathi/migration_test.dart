import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:drive_saathi/data/db/app_database.dart';
import 'package:flutter_test/flutter_test.dart';

import 'generated/schema.dart';

/// Schema v1 is the first schema users get. A fresh install must build
/// exactly the snapshot in drift_schemas/, and every later migration is
/// tested from it, so user data survives updates.
///
/// After changing a table: bump `schemaVersion`, write the migration, then
/// run `dart run drift_dev make-migrations` to snapshot the new version and
/// generate the step-by-step migration tests next to this one.
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late SchemaVerifier verifier;

  setUpAll(() => verifier = SchemaVerifier(GeneratedHelper()));

  test('a fresh install creates exactly schema v1', () async {
    final schema = await verifier.schemaAt(1);
    final db = AppDatabase(schema.newConnection());
    addTearDown(db.close);
    await verifier.migrateAndValidate(db, 1);
  });

  test('the app is on schema v1', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    expect(db.schemaVersion, 1);
  });
}
