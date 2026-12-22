import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:drive_saathi/data/crash/crash_reports.dart';
import 'package:drive_saathi/data/db/app_database.dart';
import 'package:drive_saathi/data/repositories/settings_store.dart';
import 'package:drive_saathi/domain/enums.dart';
import 'package:drive_saathi/domain/preferences.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_crash_platform.dart';
import '../../helpers/test_harness.dart';

class _BrokenSettings extends MemorySettingsStore {
  @override
  Future<Map<String, String>> readAll() => throw StateError('database');
}

void main() {
  late FakeCrashPlatform platform;
  late MemorySettingsStore settings;
  late CrashReports reports;

  void begin([Map<String, String>? stored]) {
    platform = FakeCrashPlatform();
    settings = MemorySettingsStore(stored);
    reports = CrashReports(platform: platform, settings: settings);
  }

  setUp(begin);

  test('on unless it was switched off', () async {
    expect(await reports.isOn(), isTrue);
    await reports.start();
    expect(platform.events, ['on']);
  });

  test('when off, nothing is even started', () async {
    begin({CrashReports.settingKey: 'false'});
    reports.record(StateError('early'), null);
    await reports.start();
    reports.record(StateError('late'), null);
    await pumpEventQueue();
    expect(platform.events, isEmpty);
  });

  test('errors from before the choice is known wait for it', () async {
    reports.record(StateError('early'), null);
    await pumpEventQueue();
    expect(platform.events, isEmpty);
    await reports.start();
    expect(platform.events, ['on', 'send']);
  });

  test('the switch works at once, and is remembered', () async {
    await reports.start();
    final done = reports.setOn(false);
    reports.record(StateError('right after'), null);
    await done;
    reports.record(StateError('later'), null);
    await pumpEventQueue();
    expect(platform.events, ['on', 'off']);
    expect((await settings.readAll())[CrashReports.settingKey], 'false');

    await reports.setOn(true);
    reports.record(StateError('on again'), null);
    await pumpEventQueue();
    expect(platform.events, ['on', 'off', 'on', 'send']);
  });

  test('a report that is waiting to go is stopped by the switch', () async {
    await reports.start();
    reports.record(StateError('just before'), null);
    await reports.setOn(false);
    expect(platform.sent, isEmpty);
  });

  test('an unreadable choice counts as off', () async {
    reports = CrashReports(platform: platform, settings: _BrokenSettings());
    reports.record(StateError(''), null);
    await reports.start();
    reports.record(StateError(''), null);
    await pumpEventQueue();
    expect(platform.events, isEmpty);
  });

  test('trouble with sending never reaches the app', () async {
    platform.broken = true;
    await reports.start();
    reports.record(StateError(''), null);
    await reports.setOn(false);
    await reports.setOn(true);
    await pumpEventQueue();
    expect(platform.sent, isEmpty);
  });

  test('an error that repeats is not sent for ever', () async {
    await reports.start();
    for (var i = 0; i < 100; i++) {
      reports.record(StateError(''), null);
    }
    await pumpEventQueue();
    expect(platform.sent, hasLength(CrashReports.maxPerRun));
  });

  test('a database error leaves plates, notes and amounts behind', () async {
    final db = testDatabase();
    addTearDown(db.close);
    Object? error;
    StackTrace? stack;
    try {
      await db
          .into(db.expenses)
          .insert(
            ExpensesCompanion.insert(
              vehicleId: 'LEA-1234',
              amountMinor: 804099,
              category: ExpenseCategory.parking,
              currency: 'PKR',
              occurredAt: DateTime.utc(2026),
              note: const Value('paid by Ali 0300 1234567'),
            ),
          );
    } on Object catch (e, s) {
      (error, stack) = (e, s);
    }
    // The wording really holds them, or this test would prove nothing.
    expect('$error', allOf(contains('LEA-1234'), contains('804099')));
    expect('$error', contains('paid by Ali 0300 1234567'));

    await reports.start();
    reports.record(error!, stack);
    await pumpEventQueue();
    final sent = platform.sent.single;
    expect(sent.kind, 'SqliteException code 787');
    for (final secret in ['LEA-1234', '804099', 'Ali', '0300']) {
      expect('$sent ${sent.stack}', isNot(contains(secret)));
    }
    expect('${sent.stack}', isNotEmpty);
  });

  test('the same on a phone, where the database has its own thread', () async {
    final folder = Directory.systemTemp.createTempSync('crash_reports_test');
    addTearDown(() => folder.deleteSync(recursive: true));
    final db = AppDatabase(
      NativeDatabase.createInBackground(File('${folder.path}/test.sqlite')),
    );
    addTearDown(db.close);
    await reports.start();
    try {
      await db.customStatement(
        'INSERT INTO vehicles (id, name) VALUES (?, ?)',
        ['LEA-1234', null],
      );
    } on Object catch (error, stack) {
      expect('$error', contains('LEA-1234'));
      expect(error, isNot(isA<SqliteException>()));
      reports.record(error, stack);
    }
    await pumpEventQueue();
    final sent = platform.sent.single;
    expect(sent.kind, 'SqliteException code 1299');
    expect('${sent.stack}', isNot(contains('LEA')));
  });

  test('errors nobody caught are reported, and shown as before', () async {
    final before = FlutterError.onError;
    addTearDown(() => FlutterError.onError = before);
    final shown = <FlutterErrorDetails>[];
    FlutterError.onError = shown.add;
    final dispatcher = PlatformDispatcher.instance;
    addTearDown(() => dispatcher.onError = null);
    reports.listen(dispatcher);
    await reports.start();

    FlutterError.onError!(
      FlutterErrorDetails(
        exception: FlutterError('Text "LEA-1234" is too wide'),
        library: 'rendering library',
        context: ErrorDescription('while drawing LEA-1234'),
      ),
    );
    // False: Android still prints it in the phone's own log.
    expect(
      dispatcher.onError!(StateError('LEA-1234'), StackTrace.empty),
      isFalse,
    );
    await pumpEventQueue();
    expect(shown, hasLength(1));
    expect(platform.sent.map((e) => e.kind), [
      'FlutterError in rendering library',
      'StateError',
    ]);
  });

  test('a restored backup cannot change the choice', () {
    expect(
      AppPreferences.storageKeys,
      isNot(contains(CrashReports.settingKey)),
    );
  });
}
