import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:drive_saathi/data/alerts/alert_service.dart';
import 'package:drive_saathi/data/db/app_database.dart';
import 'package:drive_saathi/data/repositories/reminder_repository.dart';
import 'package:drive_saathi/data/repositories/settings_store.dart';
import 'package:drive_saathi/data/repositories/vehicle_repository.dart';
import 'package:drive_saathi/domain/alert_planner.dart';
import 'package:drive_saathi/domain/enums.dart';
import 'package:drive_saathi/domain/local_calendar.dart';
import 'package:drive_saathi/platform/alerts_platform.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

const km = 1000;

void main() {
  late AppDatabase db;
  late MemorySettingsStore settings;
  late FakeAlerts alerts;
  late AlertService service;
  late ReminderRepository reminders;
  late String carId;
  var now = DateTime.utc(2026, 12, 21, 12);

  setUpAll(tzdata.initializeTimeZones);

  setUp(() async {
    now = DateTime.utc(2026, 12, 21, 12);
    db = AppDatabase(NativeDatabase.memory());
    settings = MemorySettingsStore({'language': 'en'});
    alerts = FakeAlerts();
    reminders = ReminderRepository(db);
    service = AlertService(
      db: db,
      settings: settings,
      platform: alerts,
      calendar: ZoneCalendar(tz.getLocation('Asia/Karachi')),
      clock: () => now,
    );
    carId = await VehicleRepository(db).add(
      const VehicleInput(
        name: 'City car',
        type: VehicleType.car,
        primaryFuel: FuelType.petrol,
      ),
      odometerM: 42000 * km,
    );
  });

  tearDown(() => db.close());

  Future<String> addInsurance({bool enabled = true}) => reminders.add(
    ReminderInput(
      vehicleId: carId,
      kind: ReminderKind.insurance,
      dueDate: DateTime.utc(2027, 1, 10),
      repeatDays: 365,
      isEnabled: enabled,
    ),
  );

  Future<String> addOil() => reminders.add(
    ReminderInput(
      vehicleId: carId,
      kind: ReminderKind.oilChange,
      dueOdometerM: 42800 * km,
      repeatDistanceM: 5000 * km,
    ),
  );

  Future<void> setOdometer(int metres) =>
      (db.update(db.vehicles)..where((v) => v.id.equals(carId))).write(
        VehiclesCompanion(odometerM: Value(metres)),
      );

  test('schedules the 7-day and 1-day alerts with English texts', () async {
    final id = await addInsurance();
    final run = await service.run();

    expect(run.scheduled, 2);
    expect(alerts.channelName, 'Reminders');
    final list = alerts.scheduled.values.toList()
      ..sort((a, b) => a.atUtc!.compareTo(b.atUtc!));
    expect(list.map((m) => m.atUtc), [
      DateTime.utc(2027, 1, 3, 4),
      DateTime.utc(2027, 1, 9, 4),
    ]);
    expect(list.map((m) => m.title), [
      'Insurance is due in 7 days',
      'Insurance is due tomorrow',
    ]);
    expect(list.first.body, '\u2068City car\u2069 · due Jan 10, 2027');
    expect(list.every((m) => m.reminderId == id), isTrue);
    expect(alerts.shown, isEmpty);
  });

  test('alert texts and channel in Urdu and Arabic', () async {
    await addInsurance();
    await settings.writeAll({'language': 'ur'});
    await service.run();
    expect(alerts.channelName, 'یاد دہانیاں');
    expect(
      alerts.scheduled.values.map((m) => m.title),
      contains('انشورنس 7 دن میں ہے'),
    );

    await settings.writeAll({'language': 'ar'});
    await service.run();
    expect(alerts.channelName, 'التذكيرات');
    expect(
      alerts.scheduled.values.map((m) => m.title),
      containsAll(['موعد التأمين بعد 7 أيام', 'موعد التأمين غدًا']),
    );

    // Eastern Arabic digits when chosen in settings.
    await settings.writeAll({'digit_style': 'arabicIndic'});
    await service.run();
    expect(
      alerts.scheduled.values.map((m) => m.title),
      contains('موعد التأمين بعد ٧ أيام'),
    );
  });

  test('planning again replaces alerts instead of adding copies', () async {
    await addInsurance();
    await service.run();
    await service.run();
    expect(alerts.scheduled, hasLength(2));
  });

  test('nothing for a disabled or deleted reminder', () async {
    await addInsurance(enabled: false);
    final id = await addInsurance();
    await service.run();
    expect(alerts.scheduled, hasLength(2));
    expect(alerts.scheduled.values.every((m) => m.reminderId == id), isTrue);

    await reminders.delete(id);
    await service.run();
    expect(alerts.scheduled, isEmpty);
  });

  test('nothing for the reminders of a deleted vehicle', () async {
    await addInsurance();
    final deletion = await VehicleRepository(db).delete(carId);
    await service.run();
    expect(alerts.scheduled, isEmpty);

    // Even if only the vehicle row is hidden, its reminders stay quiet.
    await VehicleRepository(db).restore(deletion);
    await (db.update(db.vehicles)..where((v) => v.id.equals(carId))).write(
      VehiclesCompanion(deletedAt: Value(now)),
    );
    await service.run();
    expect(alerts.scheduled, isEmpty);
  });

  test(
    'km alert shows once when the odometer reaches the due reading',
    () async {
      final id = await addOil();
      await service.run();
      expect(alerts.shown, isEmpty);

      await setOdometer(42800 * km);
      await service.run();
      expect(alerts.shown.single.title, 'Oil change is due now');
      expect(
        alerts.shown.single.body,
        '\u2068City car\u2069 has reached 42,800\u00A0km.',
      );
      expect(alerts.shown.single.reminderId, id);

      await service.run();
      expect(alerts.shown, hasLength(1));

      // Done at 42,900 km: due again at 47,900, alerts again once reached.
      await reminders.markDone(
        id,
        doneDay: DateTime.utc(2026, 12, 21),
        odometerM: 42900 * km,
      );
      await setOdometer(47900 * km);
      await service.run();
      expect(alerts.shown, hasLength(2));
    },
  );

  test('a km alert waits while alerts are off, then shows once', () async {
    await addOil();
    await setOdometer(42900 * km);
    alerts.enabled = false;
    await service.run();
    expect(alerts.shown, isEmpty);
    expect((await settings.readAll())[AlertKeys.kmAlerted], isNull);

    // Turned on later: the alert was not lost.
    alerts.enabled = true;
    await service.run();
    expect(alerts.shown.single.title, 'Oil change is due now');
    await service.run();
    expect(alerts.shown, hasLength(1));
  });

  test('dev check shows date alerts due within a week at once', () async {
    await addInsurance();
    now = DateTime.utc(2027, 1, 7, 12);
    final run = await service.run(devPreviews: true);
    expect(run.shown, 1);
    expect(alerts.shown.single.title, 'Insurance is due in 3 days');
    // The real 1-day alert is still planned.
    expect(alerts.scheduled.values.single.atUtc, DateTime.utc(2027, 1, 9, 4));
  });

  test('a dev alert time moves the planned alerts', () async {
    await addInsurance();
    await settings.writeAll({AlertKeys.devAlertTime: '18:30'});
    await service.run();
    expect(
      alerts.scheduled.values.map((m) => m.atUtc),
      containsAll([DateTime.utc(2027, 1, 3, 13, 30)]),
    );
  });

  test('alert ids match the planner ids', () async {
    final id = await addInsurance();
    await service.run();
    expect(alerts.scheduled.keys.toSet(), {
      AlertPlanner.notificationId(id, AlertKind.weekBefore),
      AlertPlanner.notificationId(id, AlertKind.dayBefore),
    });
  });
}
