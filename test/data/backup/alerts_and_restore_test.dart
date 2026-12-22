import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:drive_saathi/data/alerts/alert_service.dart';
import 'package:drive_saathi/data/backup/backup_service.dart';
import 'package:drive_saathi/data/db/app_database.dart';
import 'package:drive_saathi/data/repositories/reminder_repository.dart';
import 'package:drive_saathi/data/repositories/settings_store.dart';
import 'package:drive_saathi/data/repositories/vehicle_repository.dart';
import 'package:drive_saathi/domain/enums.dart';
import 'package:drive_saathi/domain/local_calendar.dart';
import 'package:drive_saathi/platform/alerts_platform.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../../helpers/backup_fixture.dart';

/// The daily check runs beside the app, on its own connection. A restore
/// must neither break it nor leave alerts of the replaced data waiting.
void main() {
  late Directory root;
  late AppDatabase app;
  late AppDatabase daily;
  late BackupService service;
  final now = DateTime.utc(2026, 12, 21, 12);

  /// Each on its own thread, like the app and the background check.
  AppDatabase open() => AppDatabase(
    DatabaseConnection(
      NativeDatabase.createInBackground(
        File('${root.path}/live.sqlite'),
        setup: (db) => db.execute('PRAGMA busy_timeout = 5000'),
      ),
      closeStreamsSynchronously: true,
    ),
  );

  AlertService check(AppDatabase db, AlertsPlatform platform) => AlertService(
    db: db,
    settings: DriftSettingsStore(db),
    platform: platform,
    calendar: ZoneCalendar(tz.getLocation('Asia/Karachi')),
    clock: () => now,
  );

  /// A car with one date reminder and one km reminder that is already due.
  Future<(String, String)> addCar(String name) async {
    final car = await VehicleRepository(app).add(
      VehicleInput(
        name: name,
        type: VehicleType.car,
        primaryFuel: FuelType.petrol,
      ),
      odometerM: 42000 * 1000,
    );
    final reminders = ReminderRepository(app);
    final dated = await reminders.add(
      ReminderInput(
        vehicleId: car,
        kind: ReminderKind.insurance,
        dueDate: DateTime.utc(2027, 1, 10),
      ),
    );
    final km = await reminders.add(
      ReminderInput(
        vehicleId: car,
        kind: ReminderKind.oilChange,
        dueOdometerM: 41000 * 1000,
      ),
    );
    return (dated, km);
  }

  setUpAll(tzdata.initializeTimeZones);

  setUp(() async {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    root = Directory.systemTemp.createTempSync('alerts_restore_test');
    app = open();
    await app.customSelect('SELECT 1').get();
    daily = open();
    service = backupServiceFor(app, root);
  });

  tearDown(() async {
    await app.close();
    await daily.close();
    root.deleteSync(recursive: true);
  });

  /// Backs up "Restored car", then replaces it on the phone by "Old car".
  Future<({PreparedRestore backup, Set<String> restored, Set<String> old})>
  prepare() async {
    final (a, b) = await addCar('Restored car');
    final backup = await service.prepare((await service.create()).path);
    for (final table in ['reminders', 'odometer_readings', 'vehicles']) {
      await app.customStatement('DELETE FROM $table');
    }
    final (c, d) = await addCar('Old car');
    return (backup: backup, restored: {a, b}, old: {c, d});
  }

  for (final (moment, hook) in [
    ('while date alerts are planned', 'schedule'),
    ('while a km alert is shown', 'show'),
    ('right at the start', 'cancel'),
  ]) {
    test('a restore $moment: only the restored alerts remain', () async {
      final data = await prepare();
      late _HookedAlerts alerts;
      var restored = false;
      alerts = _HookedAlerts(hook, () async {
        if (restored) return;
        restored = true;
        await service.restore(data.backup);
      });
      await check(daily, alerts).run();

      expect(restored, isTrue);
      expect(alerts.scheduled, hasLength(2));
      expect(
        {for (final m in alerts.scheduled.values) m.reminderId},
        {data.restored.first},
      );
      // What was sent is recorded for the restored reminder only.
      final settings = await DriftSettingsStore(app).readAll();
      final sent = jsonDecode(settings[AlertKeys.kmAlerted]!) as Map;
      expect(sent.keys, [data.restored.last]);
    });
  }

  test('also when the old data has no km alert to send', () async {
    final data = await prepare();
    await ReminderRepository(app).delete(data.old.last);
    late _HookedAlerts alerts;
    var restored = false;
    alerts = _HookedAlerts('schedule', () async {
      if (restored) return;
      restored = true;
      await service.restore(data.backup);
    });
    await check(daily, alerts).run();
    expect(
      {for (final m in alerts.scheduled.values) m.reminderId},
      {data.restored.first},
    );
  });

  test('planning after a restore and after undo leaves nothing old', () async {
    final data = await prepare();
    final alerts = FakeAlerts();
    Set<String> planned() => {
      for (final m in alerts.scheduled.values) m.reminderId,
    };
    await check(app, alerts).run();
    expect(planned(), {data.old.first});
    await service.restore(data.backup);
    await check(app, alerts).run();
    expect(planned(), {data.restored.first});
    await service.undo();
    await check(app, alerts).run();
    expect(planned(), {data.old.first});
    // The old km alert was sent before the restore; undo remembers that.
    expect(
      alerts.shown.where((m) => m.reminderId == data.old.last),
      hasLength(1),
    );
  });

  test('restores and daily checks at the same time never clash', () async {
    final data = await prepare();
    final alerts = FakeAlerts();
    var done = false;
    final checks = () async {
      var runs = 0;
      while (!done) {
        await check(daily, alerts).run();
        runs++;
      }
      return runs;
    }();
    for (var i = 0; i < 10; i++) {
      await service.restore(data.backup);
      await service.undo();
    }
    await service.restore(data.backup);
    done = true;
    expect(await checks, greaterThan(3));
    await check(app, alerts).run();
    expect(
      {for (final m in alerts.scheduled.values) m.reminderId},
      {data.restored.first},
    );
  });
}

/// Runs [then] once the check reaches [at].
class _HookedAlerts extends FakeAlerts {
  _HookedAlerts(this.at, this.then);

  final String at;
  final Future<void> Function() then;

  @override
  Future<void> cancelScheduled() async {
    await super.cancelScheduled();
    if (at == 'cancel') await then();
  }

  @override
  Future<void> schedule(AlertMessage message) async {
    await super.schedule(message);
    if (at == 'schedule') await then();
  }

  @override
  Future<void> show(AlertMessage message) async {
    await super.show(message);
    if (at == 'show') await then();
  }
}
