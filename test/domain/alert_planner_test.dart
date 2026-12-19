import 'package:drive_saathi/domain/alert_planner.dart';
import 'package:drive_saathi/domain/enums.dart';
import 'package:drive_saathi/domain/local_calendar.dart';
import 'package:drive_saathi/domain/reminders.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

const km = 1000;

ReminderInfo reminder({
  String id = 'r1',
  DateTime? dueDate,
  int? dueOdometerM,
  bool isEnabled = true,
  String vehicleId = 'v',
}) => ReminderInfo(
  id: id,
  vehicleId: vehicleId,
  kind: ReminderKind.insurance,
  createdAt: DateTime.utc(2026, 10),
  dueDate: dueDate,
  dueOdometerM: dueOdometerM,
  isEnabled: isEnabled,
);

void main() {
  late LocalCalendar karachi;
  late LocalCalendar dubai;
  late LocalCalendar london;

  setUpAll(() {
    tzdata.initializeTimeZones();
    karachi = ZoneCalendar(tz.getLocation('Asia/Karachi'));
    dubai = ZoneCalendar(tz.getLocation('Asia/Dubai'));
    london = ZoneCalendar(tz.getLocation('Europe/London'));
  });

  final now = DateTime.utc(2026, 12, 21, 12);
  final due = DateTime.utc(2027, 1, 10);

  List<PlannedAlert> plan(
    List<ReminderInfo> reminders, {
    DateTime? at,
    LocalCalendar? calendar,
    AlertTime time = AlertTime.standard,
  }) => AlertPlanner.dateAlerts(
    reminders,
    nowUtc: at ?? now,
    calendar: calendar ?? karachi,
    time: time,
  );

  group('date alerts', () {
    test('7 days and 1 day before, at 9:00 Karachi time', () {
      final alerts = plan([reminder(dueDate: due)]);
      expect(alerts.map((a) => a.kind), [
        AlertKind.weekBefore,
        AlertKind.dayBefore,
      ]);
      // 9:00 in Karachi (UTC+5) is 4:00 UTC.
      expect(alerts[0].atUtc, DateTime.utc(2027, 1, 3, 4));
      expect(alerts[1].atUtc, DateTime.utc(2027, 1, 9, 4));
      expect(alerts.map((a) => a.daysBefore), [7, 1]);
    });

    test('9:00 follows the phone zone: Dubai and London', () {
      expect(
        plan([reminder(dueDate: due)], calendar: dubai).map((a) => a.atUtc),
        [DateTime.utc(2027, 1, 3, 5), DateTime.utc(2027, 1, 9, 5)],
      );
      // London in summer is UTC+1: 9:00 BST is 8:00 UTC.
      final summer = DateTime.utc(2027, 7, 1);
      expect(
        plan([reminder(dueDate: summer)], calendar: london).map((a) => a.atUtc),
        [DateTime.utc(2027, 6, 24, 8), DateTime.utc(2027, 6, 30, 8)],
      );
    });

    test('the week-before alert crosses a month edge', () {
      final alerts = plan([reminder(dueDate: DateTime.utc(2027, 2, 3))]);
      expect(alerts.first.atUtc, DateTime.utc(2027, 1, 27, 4));
    });

    test('slots already past are skipped', () {
      // 5 January: the 7-day alert (3 January) has gone.
      final alerts = plan([
        reminder(dueDate: due),
      ], at: DateTime.utc(2027, 1, 5));
      expect(alerts.single.kind, AlertKind.dayBefore);
      // 9 January at 4:00 UTC exactly: the 1-day alert is not in the future.
      expect(
        plan([reminder(dueDate: due)], at: DateTime.utc(2027, 1, 9, 4)),
        isEmpty,
      );
      expect(
        plan([reminder(dueDate: due)], at: DateTime.utc(2027, 1, 9, 3, 59)),
        hasLength(1),
      );
    });

    test('a past or km-only reminder gets no date alert', () {
      expect(plan([reminder(dueDate: DateTime.utc(2026, 12, 1))]), isEmpty);
      expect(plan([reminder(dueOdometerM: 50000 * km)]), isEmpty);
    });

    test('nothing for a disabled reminder', () {
      expect(plan([reminder(dueDate: due, isEnabled: false)]), isEmpty);
    });

    test('a set alert time moves both alerts', () {
      final alerts = plan([
        reminder(dueDate: due),
      ], time: const AlertTime(18, 30));
      expect(alerts.first.atUtc, DateTime.utc(2027, 1, 3, 13, 30));
    });

    test('alerts come out in time order across reminders', () {
      final alerts = plan([
        reminder(id: 'late', dueDate: DateTime.utc(2027, 3, 1)),
        reminder(id: 'soon', dueDate: due),
      ]);
      expect(alerts.map((a) => a.reminder.id), [
        'soon',
        'soon',
        'late',
        'late',
      ]);
    });
  });

  group('km reached', () {
    List<PlannedAlert> reached(
      List<ReminderInfo> reminders, {
      int? odometerM = 42800 * km,
      Map<String, int> alerted = const {},
    }) => AlertPlanner.kmReached(
      reminders,
      odometers: {'v': odometerM},
      alerted: alerted,
    );

    test('alerts once the odometer reaches the due reading', () {
      final r = reminder(dueOdometerM: 42800 * km);
      expect(reached([r]).single.kind, AlertKind.kmReached);
      expect(reached([r], odometerM: 42799 * km), isEmpty);
      expect(reached([r], odometerM: null), isEmpty);
    });

    test('not twice for the same due reading', () {
      final r = reminder(dueOdometerM: 42800 * km);
      expect(reached([r], alerted: {'r1': 42800 * km}), isEmpty);
      // Done, and the next due reading reached: alerts again.
      final next = reminder(dueOdometerM: 47800 * km);
      expect(
        reached([next], odometerM: 47800 * km, alerted: {'r1': 42800 * km}),
        hasLength(1),
      );
    });

    test('nothing for a disabled reminder or another vehicle', () {
      expect(
        reached([reminder(dueOdometerM: 42800 * km, isEnabled: false)]),
        isEmpty,
      );
      expect(
        reached([reminder(dueOdometerM: 1 * km, vehicleId: 'other')]),
        isEmpty,
      );
    });
  });

  test('dev previews: date reminders due within a week', () {
    final previews = AlertPlanner.upcomingDatePreviews(
      [
        reminder(id: 'in3', dueDate: DateTime.utc(2026, 12, 24)),
        reminder(id: 'tomorrow', dueDate: DateTime.utc(2026, 12, 22)),
        reminder(id: 'far', dueDate: DateTime.utc(2027, 1, 10)),
        reminder(id: 'past', dueDate: DateTime.utc(2026, 12, 20)),
        reminder(
          id: 'off',
          dueDate: DateTime.utc(2026, 12, 24),
          isEnabled: false,
        ),
      ],
      nowUtc: now,
      calendar: karachi,
    );
    expect(previews.map((p) => (p.reminder.id, p.daysBefore)), [
      ('in3', 3),
      ('tomorrow', 1),
    ]);
  });

  test('notification ids are stable and differ per alert', () {
    final a = AlertPlanner.notificationId('abc', AlertKind.weekBefore);
    expect(AlertPlanner.notificationId('abc', AlertKind.weekBefore), a);
    final ids = {
      for (final kind in AlertKind.values)
        AlertPlanner.notificationId('abc', kind),
      AlertPlanner.notificationId('abd', AlertKind.weekBefore),
    };
    expect(ids, hasLength(4));
    expect(ids.every((id) => id >= 0 && id < 0x7fffffff), isTrue);
  });

  test('alert time reads HH:MM only', () {
    expect(AlertTime.tryParse('09:00').toString(), '09:00');
    expect(AlertTime.tryParse('7:5').toString(), '07:05');
    expect(AlertTime.tryParse('24:00'), isNull);
    expect(AlertTime.tryParse('nine'), isNull);
    expect(AlertTime.tryParse(null), isNull);
  });
}
