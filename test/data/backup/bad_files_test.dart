import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:archive/archive.dart' hide ZLibDecoder;
import 'package:drift/native.dart';
import 'package:drive_saathi/data/backup/backup_format.dart';
import 'package:drive_saathi/data/backup/backup_service.dart';
import 'package:drive_saathi/data/backup/backup_zip.dart';
import 'package:drive_saathi/data/db/app_database.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../drift/drive_saathi/generated/schema_v3.dart' as v3;
import '../../helpers/backup_fixture.dart';

/// Week 4 exit check: a damaged or foreign file shows a clear message and
/// never changes the data already on the phone.
void main() {
  late Directory root;
  late AppDatabase db;
  late BackupService service;
  late String good;
  late Uint8List goodBytes;
  late Map<String, List<Map<String, Object?>>> before;

  setUp(() async {
    root = Directory.systemTemp.createTempSync('bad_files_test');
    db = fileDatabase('${root.path}/live.sqlite');
    service = backupServiceFor(db, root);
    await saveFullFixture(db);
    good = '${root.path}/good.zip';
    (await service.create()).copySync(good);
    await service.clean();
    goodBytes = File(good).readAsBytesSync();
    // What is on the phone now differs from what the file holds.
    await db.customStatement("UPDATE vehicles SET name = 'On the phone'");
    before = await dumpAll(db);
  });

  tearDown(() async {
    await db.close();
    root.deleteSync(recursive: true);
  });

  /// Opens [path], expects [problem], and that nothing changed or was left.
  Future<void> refuses(String path, BackupProblem problem) async {
    await expectLater(
      service.prepare(path).then(service.restore),
      throwsA(
        isA<BackupException>().having((e) => e.problem, 'problem', problem),
      ),
    );
    expect(await dumpAll(db), before, reason: 'the data must not change');
    expect(await service.undoable(), isNull);
    final left = [
      for (final folder in ['cache', 'private'])
        if (Directory('${root.path}/$folder').existsSync())
          ...Directory('${root.path}/$folder')
              .listSync(recursive: true)
              .whereType<File>(),
    ];
    expect(left, isEmpty, reason: 'no files may be left behind');
  }

  Future<void> refusesBytes(List<int> bytes, BackupProblem problem) {
    final path = '${root.path}/bad.zip';
    File(path).writeAsBytesSync(bytes);
    return refuses(path, problem);
  }

  /// The good backup's files, changed by [edit], zipped again.
  Uint8List rezip(void Function(Map<String, List<int>> files) edit) {
    final files = <String, List<int>>{
      for (final f in ZipDecoder().decodeBytes(goodBytes)) f.name: f.content,
    };
    edit(files);
    final archive = Archive();
    files.forEach((name, data) => archive.add(ArchiveFile.bytes(name, data)));
    return ZipEncoder().encodeBytes(archive);
  }

  List<int> editInfo(List<int> info, void Function(Map<String, dynamic>) edit) {
    final json = jsonDecode(utf8.decode(info)) as Map<String, dynamic>;
    edit(json);
    return utf8.encode(jsonEncode(json));
  }

  /// A backup whose database was changed by [statements] but whose info file
  /// and checksum are right, as an attacker would make it.
  Future<String> forged(
    List<String> statements, {
    Map<String, int> alsoCount = const {},
  }) async {
    final path = '${root.path}/forged.sqlite';
    BackupZip.unpack(
      zipPath: good,
      databasePath: path,
      currentSchema: db.schemaVersion,
    );
    // The plain tables, without the app's own rules.
    final raw = v3.DatabaseAtV3(NativeDatabase(File(path)));
    for (final statement in statements) {
      await raw.customStatement(statement);
    }
    await raw.close();
    final info = ZipDecoder().decodeBytes(goodBytes).findFile('manifest.json')!;
    final records =
        (jsonDecode(utf8.decode(info.content)) as Map)['records'] as Map;
    final zip = '${root.path}/forged.zip';
    BackupZip.pack(
      databasePath: path,
      zipPath: zip,
      appVersion: '0.1.0',
      schemaVersion: db.schemaVersion,
      createdAt: DateTime.utc(2026, 12, 20),
      records: {...records.cast<String, int>(), ...alsoCount},
    );
    File(path).deleteSync();
    return zip;
  }

  test(
    'the unchanged file is accepted, so the tests below mean something',
    () async {
      await service.prepare(good);
      await service.prepare(await forged(const []));
      File('${root.path}/again.zip').writeAsBytesSync(rezip((_) {}));
      await service.prepare('${root.path}/again.zip');
    },
  );

  group('cut off', () {
    for (final (name, keep) in [
      ('in the middle', (int n) => n ~/ 2),
      ('10 bytes before the end', (int n) => n - 10),
      ('after the first kilobyte', (int n) => 1024),
      ('after 4 bytes', (int n) => 4),
    ]) {
      test(name, () async {
        await refusesBytes(
          goodBytes.sublist(0, keep(goodBytes.length)),
          BackupProblem.cutOff,
        );
      });
    }
  });

  group('not a zip', () {
    test('a photo', () async {
      await refusesBytes([
        0xff, 0xd8, 0xff, 0xe0, //
        ...List.generate(5000, (i) => i % 251),
      ], BackupProblem.notZip);
    });
    test('text', () => refusesBytes(utf8.encode('hi'), BackupProblem.notZip));
    test('an empty file', () => refusesBytes([], BackupProblem.notZip));
    test('a bare database', () async {
      await refuses('${root.path}/live.sqlite', BackupProblem.notZip);
    });
    test('a file that is gone', () async {
      await refuses('${root.path}/nothing.zip', BackupProblem.failed);
    });
  });

  group('a zip that is not ours', () {
    test('of photos', () async {
      final zip = Archive()
        ..add(ArchiveFile.bytes('IMG_1.jpg', [1, 2, 3]))
        ..add(ArchiveFile.bytes('IMG_2.jpg', [4, 5, 6]));
      await refusesBytes(
        ZipEncoder().encodeBytes(zip),
        BackupProblem.notBackup,
      );
    });
    test('with no files', () async {
      await refusesBytes(
        ZipEncoder().encodeBytes(Archive()),
        BackupProblem.notBackup,
      );
    });
    test("with another app's manifest.json", () async {
      await refusesBytes(
        rezip((f) => f['manifest.json'] = utf8.encode('{"name":"web app"}')),
        BackupProblem.notBackup,
      );
    });
    test('with a manifest.json that is not JSON or not text', () async {
      await refusesBytes(
        rezip((f) => f['manifest.json'] = utf8.encode('hello')),
        BackupProblem.notBackup,
      );
      await refusesBytes(
        rezip((f) => f['manifest.json'] = [0xff, 0xfe, 0x80]),
        BackupProblem.notBackup,
      );
    });
  });

  group('changed contents', () {
    test('one bit, anywhere in the file: refused, or truly the same', () {
      // A changed bit is harmless only where the zip has room for it, such
      // as the entry's date. Then what comes out must be identical.
      final path = '${root.path}/bad.zip';
      final out = '${root.path}/out.sqlite';
      Uint8List unpack(String zip) {
        BackupZip.unpack(
          zipPath: zip,
          databasePath: out,
          currentSchema: db.schemaVersion,
        );
        return File(out).readAsBytesSync();
      }

      final original = BackupZip.hashOf(unpack(good));
      final random = Random(1);
      var refused = 0;
      const tries = 400;
      for (var i = 0; i < tries; i++) {
        final bytes = Uint8List.fromList(goodBytes);
        bytes[i * bytes.length ~/ tries] ^= 1 << random.nextInt(8);
        File(path).writeAsBytesSync(bytes);
        try {
          expect(BackupZip.hashOf(unpack(path)), original);
        } on BackupException {
          refused++;
        }
      }
      expect(refused, greaterThan(tries * 0.9));
    });
    test('a scrambled part of the zipped database', () async {
      final bytes = Uint8List.fromList(goodBytes);
      final middle = bytes.length ~/ 2;
      bytes.fillRange(middle, middle + 64, 0x5A);
      await refusesBytes(bytes, BackupProblem.checksum);
    });
    test('another database put inside', () async {
      await refusesBytes(
        rezip((f) {
          final other = [...f['drive_saathi.sqlite']!];
          other[other.length - 1] ^= 1;
          f['drive_saathi.sqlite'] = other;
        }),
        BackupProblem.checksum,
      );
    });
    test('a wrong checksum in the info file', () async {
      await refusesBytes(
        rezip(
          (f) => f['manifest.json'] = editInfo(
            f['manifest.json']!,
            (json) => json['sha256'] = '0' * 64,
          ),
        ),
        BackupProblem.checksum,
      );
    });
  });

  group('a newer version', () {
    test('of the app', () async {
      await refusesBytes(
        rezip(
          (f) => f['manifest.json'] = editInfo(
            f['manifest.json']!,
            (json) => json['schemaVersion'] = db.schemaVersion + 1,
          ),
        ),
        BackupProblem.newerVersion,
      );
    });
    test(
      'of the backup format, even with files and fields unknown today',
      () async {
        await refusesBytes(
          rezip((f) {
            f['manifest.json'] = editInfo(f['manifest.json']!, (json) {
              json
                ..['formatVersion'] = 2
                ..remove('sha256')
                ..['parts'] = <int>[1];
            });
            f['photos/1.jpg'] = [1];
          }),
          BackupProblem.newerVersion,
        );
      },
    );
  });

  group('too large', () {
    BackupService limited(BackupLimits limits) => service = BackupService(
      db: db,
      folders: service.folders,
      clock: service.clock,
      limits: limits,
    );

    test('zipped', () async {
      limited(BackupLimits(zipBytes: goodBytes.length - 1));
      await refuses(good, BackupProblem.tooLarge);
    });
    test('unzipped, as the zip says itself', () async {
      // 61 MB of zeros zip down to a few hundred kilobytes.
      final bomb = rezip(
        (f) => f['drive_saathi.sqlite'] = Uint8List(61 * 1024 * 1024),
      );
      expect(bomb.length, lessThan(1024 * 1024));
      await refusesBytes(bomb, BackupProblem.tooLarge);
    });
    test('unzipped, while the zip claims to be small', () async {
      final bomb = rezip(
        (f) => f['drive_saathi.sqlite'] = Uint8List(4 * 1024 * 1024),
      );
      // Change the size in the list at the end from 4 MB to 1000 bytes.
      final view = ByteData.sublistView(bomb);
      var changed = 0;
      for (var i = 0; i + 46 < bomb.length; i++) {
        if (view.getUint32(i, Endian.little) == 0x02014b50 &&
            view.getUint32(i + 24, Endian.little) == 4 * 1024 * 1024) {
          view.setUint32(i + 24, 1000, Endian.little);
          changed++;
        }
      }
      expect(changed, 1);
      limited(const BackupLimits(databaseBytes: 1024 * 1024));
      await refusesBytes(bomb, BackupProblem.tooLarge);
    });
    test('an info file of 1 MB', () async {
      await refusesBytes(
        rezip((f) => f['manifest.json'] = Uint8List(1024 * 1024)),
        BackupProblem.tooLarge,
      );
    });
  });

  group('unexpected entries', () {
    for (final name in [
      'extra.txt',
      '../../databases/drive_saathi.sqlite',
      '/data/data/evil',
      'folder/drive_saathi.sqlite',
      r'..\evil.txt',
      'MANIFEST.JSON',
    ]) {
      test(name, () async {
        await refusesBytes(
          rezip((f) => f[name] = utf8.encode('x')),
          BackupProblem.unexpectedFiles,
        );
        expect(
          root.parent.listSync().map((e) => e.path),
          isNot(contains(contains('evil'))),
        );
      });
    }
    test('the database twice', () async {
      // Zip tools disagree on which copy counts, so neither is trusted.
      // Written with a same-length name, renamed in the finished bytes.
      final zip = rezip((f) => f['drive_saathi.sqlitX'] = [1, 2, 3]);
      final text = latin1.decode(zip);
      await refusesBytes(
        latin1.encode(text.replaceAll('sqlitX', 'sqlite')),
        BackupProblem.unexpectedFiles,
      );
    });
    test('no database at all', () async {
      await refusesBytes(
        rezip((f) => f.remove('drive_saathi.sqlite')),
        BackupProblem.damagedRecords,
      );
    });
  });

  group('damaged or dangerous records, with a right checksum', () {
    test('not a database', () async {
      await refusesBytes(
        rezip((f) {
          final data = utf8.encode('not a database' * 20);
          f['drive_saathi.sqlite'] = data;
          f['manifest.json'] = editInfo(
            f['manifest.json']!,
            (json) => json['sha256'] = BackupZip.hashOf(data),
          );
        }),
        BackupProblem.damagedRecords,
      );
    });
    test('a broken page', () async {
      await refusesBytes(
        rezip((f) {
          final data = Uint8List.fromList(f['drive_saathi.sqlite']!);
          // Wipe the second page, which holds a table.
          data.fillRange(4096, 8192, 0xAA);
          f['drive_saathi.sqlite'] = data;
          f['manifest.json'] = editInfo(
            f['manifest.json']!,
            (json) => json['sha256'] = BackupZip.hashOf(data),
          );
        }),
        BackupProblem.damagedRecords,
      );
    });
    test('an index that does not match its table', () async {
      await refuses(
        await forged([
          'PRAGMA writable_schema = ON',
          'UPDATE sqlite_schema '
              "SET sql = replace(sql, 'filled_at', 'updated_at') "
              "WHERE name = 'fuel_logs_vehicle_filled'",
          'PRAGMA writable_schema = OFF',
        ]),
        BackupProblem.damagedRecords,
      );
    });
    test('a trigger', () async {
      await refuses(
        await forged([
          'CREATE TRIGGER evil AFTER INSERT ON vehicles '
              'BEGIN DELETE FROM fuel_logs; END',
        ]),
        BackupProblem.damagedRecords,
      );
    });
    test('a view', () async {
      await refuses(
        await forged(['CREATE VIEW evil AS SELECT * FROM vehicles']),
        BackupProblem.damagedRecords,
      );
    });
    test('a view in place of a table', () async {
      await refuses(
        await forged([
          'ALTER TABLE expenses RENAME TO e2',
          'CREATE VIEW expenses AS SELECT * FROM e2',
        ]),
        BackupProblem.damagedRecords,
      );
    });
    test('an extra table', () async {
      await refuses(
        await forged(['CREATE TABLE evil (x)'], alsoCount: {'evil': 0}),
        BackupProblem.damagedRecords,
      );
    });
    test('a virtual table', () async {
      await refuses(
        await forged(['CREATE VIRTUAL TABLE evil USING fts5(x)']),
        BackupProblem.damagedRecords,
      );
    });
    test('a log of a vehicle that is not there', () async {
      await refuses(
        await forged([
          'PRAGMA foreign_keys = OFF',
          "UPDATE fuel_logs SET vehicle_id = 'nobody'",
        ]),
        BackupProblem.damagedRecords,
      );
    });
    test('fewer rows than the info file says', () async {
      await refuses(
        await forged(['DELETE FROM expenses']),
        BackupProblem.damagedRecords,
      );
    });
    test('a kind of fuel that does not exist', () async {
      await refuses(
        await forged(["UPDATE fuel_logs SET fuel_type = 'water'"]),
        BackupProblem.damagedRecords,
      );
    });
    test('a name longer than the app allows', () async {
      await refuses(
        await forged(["UPDATE vehicles SET name = '${'x' * 61}'"]),
        BackupProblem.damagedRecords,
      );
    });
    test('a missing column', () async {
      await refuses(
        await forged(['ALTER TABLE expenses DROP COLUMN note']),
        BackupProblem.damagedRecords,
      );
    });
    test('another schema version than the info file says', () async {
      await refuses(
        await forged(['PRAGMA user_version = 2']),
        BackupProblem.damagedRecords,
      );
    });
  });

  group('while restoring', () {
    test('a failure halfway through the copy changes nothing', () async {
      final prepared = await service.prepare(good);
      // The live database refuses the tenth expense or later fill-up.
      await db.customStatement(
        'CREATE TEMP TRIGGER halfway BEFORE INSERT ON main.expenses '
        'WHEN (SELECT COUNT(*) FROM expenses) >= 5 '
        "BEGIN SELECT RAISE(ABORT, 'halfway'); END",
      );
      await expectLater(
        service.restore(prepared),
        throwsA(
          isA<BackupException>().having(
            (e) => e.problem,
            'problem',
            BackupProblem.failed,
          ),
        ),
      );
      expect(await dumpAll(db), before);
      expect(await service.undoable(), isNull);
      expect(
        Directory('${root.path}/private/restore_undo').listSync(),
        isEmpty,
      );
      // And it works once the cause is gone.
      await db.customStatement('DROP TRIGGER temp.halfway');
      await service.restore(prepared);
      expect(await dumpAll(db), isNot(before));
    });

    test('a full phone changes nothing and says so', () async {
      // Make room for a small set of data only, then restore a larger one.
      final prepared = await service.prepare(
        await forged(["UPDATE expenses SET note = printf('%05000d', 1)"]),
      );
      for (final table in [
        'reminders',
        'odometer_readings',
        'service_records',
        'expenses',
        'fuel_logs',
        'vehicles',
      ]) {
        await db.customStatement('DELETE FROM $table');
      }
      await db.customStatement('VACUUM');
      before = await dumpAll(db);
      final pages =
          (await db.customSelect('PRAGMA page_count').getSingle())
                  .data
                  .values
                  .single
              as int;
      await db.customStatement('PRAGMA max_page_count = ${pages + 1}');
      await expectLater(
        service.restore(prepared),
        throwsA(
          isA<BackupException>().having(
            (e) => e.problem,
            'problem',
            BackupProblem.noSpace,
          ),
        ),
      );
      expect(await dumpAll(db), before);
      expect(await service.undoable(), isNull);
    });

    test('a full phone while a file is written is recognised', () {
      const full = FileSystemException(
        'writeFrom failed',
        'x',
        OSError('No space left on device', 28),
      );
      expect(BackupException.from(full).problem, BackupProblem.noSpace);
      const other = FileSystemException('x', 'x', OSError('Denied', 13));
      expect(BackupException.from(other).problem, BackupProblem.failed);
    });
  });
}
