import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:drift/native.dart';
import 'package:drive_saathi/app/app_version.dart';
import 'package:drive_saathi/data/alerts/alert_service.dart';
import 'package:drive_saathi/data/backup/backup_database.dart';
import 'package:drive_saathi/data/backup/backup_format.dart';
import 'package:drive_saathi/data/backup/backup_service.dart';
import 'package:drive_saathi/data/backup/backup_zip.dart';
import 'package:drive_saathi/data/db/app_database.dart';
import 'package:drive_saathi/data/repositories/ledger_repository.dart';
import 'package:drive_saathi/data/repositories/settings_store.dart';
import 'package:drive_saathi/domain/enums.dart';
import 'package:drive_saathi/domain/local_calendar.dart';
import 'package:drive_saathi/domain/numbers.dart';
import 'package:drive_saathi/domain/preferences.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../../drift/drive_saathi/generated/schema_v1.dart' as v1;
import '../../drift/drive_saathi/generated/schema_v2.dart' as v2;
import '../../helpers/backup_fixture.dart';
import '../../helpers/numbers_fixture.dart';

/// Week 4 exit check: delete and reinstall the app, restore the backup, and
/// every number matches.
void main() {
  late Directory root;
  late AppDatabase db;
  late BackupService service;

  setUpAll(tzdata.initializeTimeZones);

  setUp(() {
    root = Directory.systemTemp.createTempSync('backup_test');
    db = fileDatabase('${root.path}/live.sqlite');
    service = backupServiceFor(db, root);
  });

  tearDown(() async {
    await db.close();
    root.deleteSync(recursive: true);
  });

  /// The app after a reinstall: an empty database and empty folders.
  Future<BackupService> reinstall() async {
    await db.close();
    File('${root.path}/live.sqlite').deleteSync();
    Directory('${root.path}/cache').deleteSync(recursive: true);
    db = fileDatabase('${root.path}/live.sqlite');
    return service = backupServiceFor(db, root);
  }

  Future<String> backUp() async {
    final kept = '${root.path}/kept.zip';
    (await service.create()).copySync(kept);
    return kept;
  }

  test(
    'back up, wipe, restore: every record and setting is the same',
    () async {
      await saveFullFixture(db);
      final before = visible(await dumpAll(db));
      // Every table really is covered.
      for (final MapEntry(key: table, value: rows) in before.entries) {
        expect(rows, isNotEmpty, reason: table);
      }

      final zip = await backUp();
      await reinstall();
      await service.restore(await service.prepare(zip));

      expect(visible(await dumpAll(db)), before);
      final settings = await DriftSettingsStore(db).readAll();
      expect(
        AppPreferences.fromMap(settings).toMap(),
        fixturePreferences.toMap(),
      );
    },
  );

  test('every total of the Week 3 spreadsheet still matches', () async {
    final idOf = await saveFullFixture(db);
    final zip = await backUp();
    await reinstall();
    await service.restore(await service.prepare(zip));

    final numbers = Numbers(
      await LedgerRepository(db).load(),
      currency: 'PKR',
      calendar: ZoneCalendar(tz.getLocation('Asia/Karachi')),
    );
    final rows = readFixtureCsv('test/fixtures/week3_numbers_expected.csv');
    expect(rows.length, greaterThan(200));
    for (final row in rows) {
      expectFixtureNumber(numbers, row, idOf);
    }
  });

  test('no deleted record, or its text, is in the file', () async {
    await saveFullFixture(db);
    // The live file really does hold every one of these texts.
    final live = File('${root.path}/live.sqlite').readAsBytesSync();
    for (final text in deletedTexts) {
      expect(holdsText(live, text), isTrue, reason: '$text in the live file');
    }

    final zip = await backUp();
    final copy = '${root.path}/copy.sqlite';
    final manifest = BackupZip.unpack(
      zipPath: zip,
      databasePath: copy,
      currentSchema: db.schemaVersion,
    );
    final bytes = File(copy).readAsBytesSync();
    for (final text in deletedTexts) {
      expect(holdsText(bytes, text), isFalse, reason: text);
      expect(holdsText(File(zip).readAsBytesSync(), text), isFalse);
    }
    // Text of live records is there, so the search itself works.
    expect(holdsText(bytes, 'LEA-1234'), isTrue);

    final inside = fileDatabase(copy);
    addTearDown(inside.close);
    final dump = await dumpAll(inside);
    expect(dump, visible(dump));
    expect(dump, visible(await dumpAll(db)));
    expect(manifest.records, {
      for (final MapEntry(key: table, value: rows) in dump.entries)
        table: rows.length,
    });
  });

  test('settings that belong to the phone are not in the file', () async {
    await saveFullFixture(db);
    await service.markBackedUp();
    final contents = (await service.prepare(await backUp())).contents;
    expect({
      for (final s in contents.settings) s.settingKey,
    }, fixturePreferences.toMap().keys.toSet());
  });

  test('the info file describes the backup', () async {
    await saveFullFixture(db);
    final file = await service.create();
    expect(file.uri.pathSegments.last, 'DriveSaathi-2026-12-21.zip');
    final zip = ZipDecoder().decodeBytes(file.readAsBytesSync());
    expect(
      {for (final f in zip) f.name},
      {'manifest.json', 'drive_saathi.sqlite'},
    );
    final info = jsonDecode(
      utf8.decode(zip.findFile('manifest.json')!.content),
    ) as Map<String, dynamic>;
    expect(info['formatVersion'], 1);
    expect(info['appVersion'], appVersion);
    expect(info['schemaVersion'], db.schemaVersion);
    expect(
      info['createdAt'],
      DateTime(2026, 12, 21, 10).toUtc().toIso8601String(),
    );
    expect(
      info['sha256'],
      BackupZip.hashOf(zip.findFile('drive_saathi.sqlite')!.content),
    );
    expect((info['records'] as Map)['vehicles'], 2);
  });

  test('the file name always has Western digits', () {
    expect(backupFileName(DateTime(2027, 1, 5)), 'DriveSaathi-2027-01-05.zip');
  });

  test('the version in backups is the version of the app', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    expect(pubspec, contains('\nversion: $appVersion\n'));
  });

  test('a new table cannot be forgotten by the backup', () async {
    await saveFullFixture(db);
    final records = (await service.prepare(await backUp())).contents;
    expect(records.vehicles, hasLength(2));
    expect(syncedTableNames(db), {
      'vehicles',
      'fuel_logs',
      'expenses',
      'service_records',
      'odometer_readings',
      'reminders',
    });
    expect(db.allTables, hasLength(7), reason: 'plus app_settings');
  });

  test('the preview counts what History shows', () async {
    await saveFullFixture(db);
    final prepared = await service.prepare(await backUp());
    final now = await service.current();
    for (final summary in [prepared.summary, now]) {
      expect(summary.vehicleNames, ['Toyota Corolla', 'ہونڈا 125']);
      expect(summary.reminderCount, 3);
    }
    expect(prepared.summary.logCount, now.logCount);
    expect(prepared.summary.logCount, greaterThan(20));
    expect(prepared.createdAt, DateTime(2026, 12, 21, 10).toUtc());
  });

  test('looking at a backup changes nothing and leaves no files', () async {
    await saveFullFixture(db);
    final zip = await backUp();
    await service.clean();
    final before = await dumpAll(db);
    await service.prepare(zip);
    expect(await dumpAll(db), before);
    expect(Directory('${root.path}/cache').listSync(recursive: true), isEmpty);
  });

  test('a restore replaces everything and merges nothing', () async {
    await saveFullFixture(db);
    final zip = await backUp();
    final before = visible(await dumpAll(db));
    // Later changes: one record edited, one deleted, one added.
    await db.customStatement(
      'UPDATE expenses SET amount_minor = 1 WHERE deleted_at IS NULL',
    );
    await db.customStatement("DELETE FROM fuel_logs WHERE vehicle_id = 'V1'");
    await db.customStatement(
      "UPDATE app_settings SET setting_value = 'ar' "
      "WHERE setting_key = 'language'",
    );
    await service.restore(await service.prepare(zip));
    final after = await dumpAll(db);
    expect(visible(after), before);
    // Deleted records from before are gone too.
    for (final table in syncedTableNames(db)) {
      expect(after[table], before[table], reason: table);
    }
  });

  test('this phone keeps its own alert and backup settings', () async {
    await saveFullFixture(db);
    final zip = await backUp();
    await service.markBackedUp();
    final last = await service.lastBackup();
    await service.restore(await service.prepare(zip));
    final settings = await DriftSettingsStore(db).readAll();
    expect(settings[AlertKeys.asked], 'true');
    expect(settings[AlertKeys.devAlertTime], '09:30');
    expect(await service.lastBackup(), last);
    // Alerts already sent were for the replaced data.
    expect(settings.containsKey(AlertKeys.kmAlerted), isFalse);
  });

  group('undo', () {
    test('brings back the exact earlier data', () async {
      await saveFullFixture(db);
      final zip = await backUp();
      // The phone then holds something else, deleted records included.
      await db.customStatement("UPDATE vehicles SET name = 'Other car'");
      await db.customStatement(
        "UPDATE app_settings SET setting_value = 'ar' "
        "WHERE setting_key = 'language'",
      );
      final before = await dumpAll(db);

      await service.restore(await service.prepare(zip));
      expect(visible(await dumpAll(db)), isNot(visible(before)));
      expect(await service.undoable(), isNotNull);

      await service.undo();
      final after = await dumpAll(db);
      after['app_settings']!.removeWhere(
        (r) => r['setting_key'] == AlertKeys.dataVersion,
      );
      expect(after, before);
      expect(await service.undoable(), isNull);
      expect(
        Directory('${root.path}/private/restore_undo').listSync(),
        isEmpty,
      );
    });

    test('after a restore on a new phone, goes back to empty', () async {
      await saveFullFixture(db);
      final zip = await backUp();
      await reinstall();
      await service.restore(await service.prepare(zip));
      await service.undo();
      final after = await dumpAll(db);
      for (final table in syncedTableNames(db)) {
        expect(after[table], isEmpty, reason: table);
      }
      final settings = await DriftSettingsStore(db).readAll();
      expect(AppPreferences.fromMap(settings).onboardingDone, isFalse);
    });

    test('is offered for 7 days, then its copy is deleted', () async {
      var now = DateTime.utc(2026, 12, 21, 10);
      service = backupServiceFor(db, root, clock: () => now);
      await saveFullFixture(db);
      await service.restore(await service.prepare(await backUp()));
      final copies = Directory('${root.path}/private/restore_undo');
      now = now.add(const Duration(days: 6, hours: 23));
      await service.clean();
      expect(await service.undoable(), isNotNull);
      expect(copies.listSync(), hasLength(1));
      now = now.add(const Duration(hours: 2));
      expect(await service.undoable(), isNull);
      await service.clean();
      expect(copies.listSync(), isEmpty);
    });

    test('a second restore keeps only the newest safety copy', () async {
      await saveFullFixture(db);
      final zip = await backUp();
      await service.restore(await service.prepare(zip));
      final middle = visible(await dumpAll(db));
      await service.restore(await service.prepare(zip));
      expect(
        Directory('${root.path}/private/restore_undo').listSync(),
        hasLength(1),
      );
      await service.undo();
      expect(visible(await dumpAll(db)), middle);
    });

    test(
      'a safety copy from a restore that never finished is removed',
      () async {
        final copies = Directory('${root.path}/private/restore_undo')
          ..createSync(recursive: true);
        File('${copies.path}/left-over.sqlite').writeAsStringSync('x');
        expect(await service.undoable(), isNull);
        await service.clean();
        expect(copies.listSync(), isEmpty);
      },
    );
  });

  group('a backup from an older version of the app', () {
    Future<void> restoreFrom(GeneratedDatabaseMaker make, int schema) async {
      final path = '${root.path}/old.sqlite';
      final counts = await make(path);
      final zip = '${root.path}/old.zip';
      BackupZip.pack(
        databasePath: path,
        zipPath: zip,
        appVersion: '0.0.$schema',
        schemaVersion: schema,
        createdAt: DateTime.utc(2026, 11, 1),
        records: counts,
      );
      final prepared = await service.prepare(zip);
      expect(prepared.summary.vehicleNames, ['Honda City']);
      await service.restore(prepared);

      final car = await db.select(db.vehicles).getSingle();
      expect(car.name, 'Honda City');
      expect(car.odometerM, 42500 * 1000);
      final fill = await db.select(db.fuelLogs).getSingle();
      expect(fill.totalMinor, 832315);
      expect(fill.note, 'آدھی ٹینکی');
      final reading = await db.select(db.odometerReadings).getSingle();
      expect(reading.odometerM, 42500 * 1000);
      final reminder = await db.select(db.reminders).getSingle();
      expect(reminder.kind, ReminderKind.oilChange);
      expect(reminder.lastDoneAt, isNull);
      final settings = await DriftSettingsStore(db).readAll();
      expect(settings['language'], 'ur');
    }

    const at = '2026-10-10T09:00:00.000Z';

    test('schema v1', () async {
      await restoreFrom((path) async {
        final old = v1.DatabaseAtV1(NativeDatabase(File(path)));
        await old.batch(
          (b) => b
            ..insert(
              old.vehicles,
              const v1.VehiclesData(
                id: 'car',
                createdAt: at,
                updatedAt: at,
                name: 'Honda City',
                type: 'car',
                primaryFuel: 'petrol',
                odometerM: 42500 * 1000,
                sortOrder: 0,
              ),
            )
            ..insert(
              old.fuelLogs,
              const v1.FuelLogsData(
                id: 'fill',
                createdAt: at,
                updatedAt: at,
                vehicleId: 'car',
                filledAt: at,
                odometerM: 42500 * 1000,
                fuelType: 'petrol',
                quantityMilli: 30500,
                unitPriceMilli: 272890,
                totalMinor: 832315,
                currency: 'PKR',
                isFullTank: 1,
                missedPrevious: 0,
                note: 'آدھی ٹینکی',
              ),
            )
            ..insert(
              old.reminders,
              const v1.RemindersData(
                id: 'oil',
                createdAt: at,
                updatedAt: at,
                vehicleId: 'car',
                kind: 'oilChange',
                dueOdometerM: 47000 * 1000,
                isEnabled: 1,
              ),
            )
            ..insert(
              old.appSettings,
              const v1.AppSettingsData(
                settingKey: 'language',
                settingValue: 'ur',
                updatedAt: at,
              ),
            ),
        );
        await old.close();
        return {
          'vehicles': 1,
          'fuel_logs': 1,
          'expenses': 0,
          'service_records': 0,
          'reminders': 1,
          'app_settings': 1,
        };
      }, 1);
    });

    test('schema v2', () async {
      await restoreFrom((path) async {
        final old = v2.DatabaseAtV2(NativeDatabase(File(path)));
        await old.batch(
          (b) => b
            ..insert(
              old.vehicles,
              const v2.VehiclesData(
                id: 'car',
                createdAt: at,
                updatedAt: at,
                name: 'Honda City',
                type: 'car',
                primaryFuel: 'petrol',
                odometerM: 42500 * 1000,
                sortOrder: 0,
              ),
            )
            ..insert(
              old.fuelLogs,
              const v2.FuelLogsData(
                id: 'fill',
                createdAt: at,
                updatedAt: at,
                vehicleId: 'car',
                filledAt: at,
                odometerM: 42500 * 1000,
                fuelType: 'petrol',
                quantityMilli: 30500,
                unitPriceMilli: 272890,
                totalMinor: 832315,
                currency: 'PKR',
                isFullTank: 1,
                missedPrevious: 0,
                note: 'آدھی ٹینکی',
              ),
            )
            ..insert(
              old.odometerReadings,
              const v2.OdometerReadingsData(
                id: 'reading',
                createdAt: at,
                updatedAt: at,
                vehicleId: 'car',
                readAt: at,
                odometerM: 42500 * 1000,
                meterReset: 0,
              ),
            )
            ..insert(
              old.reminders,
              const v2.RemindersData(
                id: 'oil',
                createdAt: at,
                updatedAt: at,
                vehicleId: 'car',
                kind: 'oilChange',
                dueOdometerM: 47000 * 1000,
                isEnabled: 1,
              ),
            )
            ..insert(
              old.appSettings,
              const v2.AppSettingsData(
                settingKey: 'language',
                settingValue: 'ur',
                updatedAt: at,
              ),
            ),
        );
        await old.close();
        return {
          'vehicles': 1,
          'fuel_logs': 1,
          'expenses': 0,
          'service_records': 0,
          'odometer_readings': 1,
          'reminders': 1,
          'app_settings': 1,
        };
      }, 2);
    });

    test('schema v3, the current one', () async {
      await saveFullFixture(db);
      final prepared = await service.prepare(await backUp());
      expect(prepared.contents.vehicles, hasLength(2));
      expect(db.schemaVersion, 3, reason: 'add a test for the new version');
    });
  });
}

/// Fills the file at [path] and returns the number of rows per table.
typedef GeneratedDatabaseMaker = Future<Map<String, int>> Function(String path);
