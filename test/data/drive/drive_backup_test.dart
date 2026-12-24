import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:drive_saathi/data/backup/backup_service.dart';
import 'package:drive_saathi/data/db/app_database.dart';
import 'package:drive_saathi/data/drive/drive_backup.dart';
import 'package:drive_saathi/data/drive/drive_storage.dart';
import 'package:drive_saathi/data/repositories/settings_store.dart';
import 'package:drive_saathi/domain/enums.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/backup_fixture.dart';

void main() {
  late Directory root;
  late AppDatabase db;
  late DriftSettingsStore settings;
  late TestDriveStorage drive;
  late DateTime now;
  late DriveBackup backup;

  setUp(() async {
    root = Directory.systemTemp.createTempSync('drive_backup_test');
    db = AppDatabase(NativeDatabase.memory());
    await saveFullFixture(db);
    settings = DriftSettingsStore(db);
    drive = TestDriveStorage(Directory('${root.path}/drive'), isTest: false);
    // Later than every change the fixture made.
    now = DateTime.now().add(const Duration(minutes: 1));
    backup = DriveBackup(
      db: db,
      settings: settings,
      drive: drive,
      clock: () => now,
      workFolder: Directory('${root.path}/work')..createSync(),
    );
  });
  tearDown(() async {
    await db.close();
    root.deleteSync(recursive: true);
  });

  Future<void> change(int records) async {
    for (var i = 0; i < records; i++) {
      await db
          .into(db.expenses)
          .insert(
            ExpensesCompanion.insert(
              vehicleId: 'V1',
              occurredAt: now.toUtc(),
              category: ExpenseCategory.toll,
              amountMinor: 5000,
              currency: 'PKR',
              updatedAt: Value(now.toUtc()),
            ),
          );
    }
  }

  test('off until the driver turns it on', () async {
    expect((await backup.status()).isOn, isFalse);
    expect(await backup.runIfDue(), isFalse);
    expect(drive.uploads, 0);

    drive.agrees = false;
    expect(await backup.connect(), isFalse);
    expect((await backup.status()).isOn, isFalse);

    drive.agrees = true;
    expect(await backup.connect(), isTrue);
    final status = await backup.status();
    expect(status.isOn, isTrue);
    expect(status.account, 'driver@example.com');
  });

  test('a copy in Drive is a complete backup, and counts as one', () async {
    await backup.connect();
    await backup.backUp();
    final copy = (await backup.copies())!.single;
    final path = '${root.path}/back.zip';
    await backup.download(copy, path, maxBytes: 10 * 1024 * 1024);

    final service = backupServiceFor(db, Directory('${root.path}/service'));
    expect((await service.prepare(path)).contents, isNotNull);
    expect(await service.lastBackup(), isNotNull);
    // Nothing is left on the phone.
    expect(Directory('${root.path}/work').listSync(), isEmpty);
  });

  test('once a week', () async {
    await backup.connect();
    expect(await backup.runIfDue(), isTrue);
    now = now.add(const Duration(days: 6, hours: 23));
    expect(await backup.runIfDue(), isFalse);
    now = now.add(const Duration(hours: 2));
    expect(await backup.runIfDue(), isTrue);
  });

  test('sooner after many changes, but at most once a day', () async {
    await backup.connect();
    await backup.backUp();
    now = now.add(const Duration(hours: 23));
    await change(DriveBackup.manyChanges);
    expect(await backup.isDue(), isFalse);

    now = now.add(const Duration(hours: 2));
    expect(await backup.isDue(), isTrue);
    await backup.backUp();
    now = now.add(const Duration(days: 2));
    await change(DriveBackup.manyChanges - 1);
    expect(await backup.isDue(), isFalse);
  });

  test('keeps the newest five', () async {
    await backup.connect();
    for (var i = 0; i < 7; i++) {
      await backup.backUp();
    }
    final copies = (await backup.copies())!;
    expect(copies, hasLength(DriveBackup.copiesKept));
    expect(copies.first.id, endsWith('0007'));
    expect(copies.last.id, endsWith('0003'));
  });

  test('an app without vehicles does not push out good copies', () async {
    await backup.connect();
    await db.customStatement(
      "UPDATE vehicles SET deleted_at = '2026-12-01T00:00:00.000Z'",
    );
    expect(await backup.isDue(), isFalse);
  });

  test('no internet: tried again later, and nothing breaks', () async {
    await backup.connect();
    drive.failNext = DriveProblem.noInternet;
    expect(await backup.runIfDue(), isFalse);
    expect((await backup.status()).lastBackup, isNull);
    expect(await backup.runIfDue(), isTrue);
  });

  test('permission taken back: says so, and stops trying', () async {
    await backup.connect();
    drive.connected = false;
    expect(await backup.runIfDue(), isFalse);
    expect((await backup.status()).needsPermission, isTrue);
    expect(await backup.isDue(), isFalse);

    await backup.connect();
    expect((await backup.status()).needsPermission, isFalse);
    expect(await backup.runIfDue(), isTrue);
  });

  test(
    'turning off keeps the copies; deleting them is a separate choice',
    () async {
      await backup.connect();
      await backup.backUp();
      await backup.turnOff(deleteCopies: false);
      expect((await backup.status()).isOn, isFalse);
      expect(await drive.list(), hasLength(1));

      await backup.turnOff(deleteCopies: true);
      expect(drive.connected, isFalse);
      expect(Directory('${root.path}/drive').listSync(), isEmpty);
      final status = await backup.status();
      expect(status.account, isNull);
      expect(status.lastBackup, isNull);
    },
  );

  test('deleted copies no longer count as the last backup', () async {
    final service = backupServiceFor(db, Directory('${root.path}/service'));
    await backup.connect();
    await backup.backUp();
    await backup.turnOff(deleteCopies: true);
    expect(await service.lastBackup(), isNull);

    // A file saved before the copies were made is still there.
    await service.markBackedUp();
    final file = await service.lastBackup();
    now = file!.add(const Duration(days: 2));
    await backup.connect();
    await backup.backUp();
    expect(await service.lastBackup(), now);
    await backup.turnOff(deleteCopies: false);
    expect(await service.lastBackup(), now);
    await backup.turnOff(deleteCopies: true);
    expect(await service.lastBackup(), file);
  });

  test(
    'when deleting fails, it stays on, so nobody believes it is gone',
    () async {
      await backup.connect();
      await backup.backUp();
      drive.failNext = DriveProblem.noInternet;
      await expectLater(
        backup.turnOff(deleteCopies: true),
        throwsA(isA<DriveException>()),
      );
      expect((await backup.status()).isOn, isTrue);
    },
  );

  test('a restore and its undo leave this phone’s choices alone', () async {
    final service = backupServiceFor(db, Directory('${root.path}/service'));
    final file = await service.create();
    // Chosen on this phone before the restore.
    const before = {
      'crashReports': 'true',
      'pro.owned': 'false',
      'drive.on': 'false',
      'usageStatistics': 'true',
      'ads.unlockedVehicles': '0',
    };
    await settings.writeAll(before);
    await service.restore(await service.prepare(file.path));
    final restored = await settings.readAll();
    for (final MapEntry(:key, :value) in before.entries) {
      expect(restored[key], value, reason: key);
    }

    // Changed after it: undo must not bring the old ones back.
    const after = {
      'crashReports': 'false',
      'pro.owned': 'true',
      'drive.on': 'true',
      'usageStatistics': 'false',
      'ads.unlockedVehicles': '2',
    };
    await settings.writeAll(after);
    await service.undo();
    final settled = await settings.readAll();
    for (final MapEntry(:key, :value) in after.entries) {
      expect(settled[key], value, reason: key);
    }
    expect(settled, isNot(contains(BackupKeys.undo)));
  });
}
