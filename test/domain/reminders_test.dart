import 'package:drive_saathi/domain/enums.dart';
import 'package:drive_saathi/domain/reminder_presets.dart';
import 'package:drive_saathi/domain/reminders.dart';
import 'package:flutter_test/flutter_test.dart';

const km = 1000;
final today = DateTime.utc(2026, 12, 21);

ReminderInfo reminder({
  String id = 'r',
  ReminderKind kind = ReminderKind.oilChange,
  DateTime? dueDate,
  int? dueOdometerM,
  int? repeatDays,
  int? repeatDistanceM,
  bool isEnabled = true,
  DateTime? lastDoneAt,
  int? lastDoneOdometerM,
  DateTime? createdAt,
}) => ReminderInfo(
  id: id,
  vehicleId: 'v',
  kind: kind,
  createdAt: createdAt ?? DateTime.utc(2026, 10),
  dueDate: dueDate,
  dueOdometerM: dueOdometerM,
  repeatDays: repeatDays,
  repeatDistanceM: repeatDistanceM,
  isEnabled: isEnabled,
  lastDoneAt: lastDoneAt,
  lastDoneOdometerM: lastDoneOdometerM,
);

ReminderStatus status(ReminderInfo r, {int? odometerM = 50000 * km}) =>
    ReminderRules.statusOf(r, today: today, odometerM: odometerM);

void main() {
  group('where a reminder stands', () {
    test('a date more than 14 days away is later', () {
      final s = status(reminder(dueDate: DateTime.utc(2027, 1, 5)));
      expect(s.stage, ReminderStage.later);
      expect(s.daysLeft, 15);
    });

    test('a date 14 days away or less is due soon', () {
      expect(
        status(reminder(dueDate: DateTime.utc(2027, 1, 4))).stage,
        ReminderStage.dueSoon,
      );
      expect(status(reminder(dueDate: today)).stage, ReminderStage.dueSoon);
    });

    test('a date that has passed is overdue', () {
      final s = status(reminder(dueDate: DateTime.utc(2026, 12, 20)));
      expect(s.stage, ReminderStage.overdue);
      expect(s.daysLeft, -1);
    });

    test('km: reached is overdue, within a tenth is due soon', () {
      final every = 5000 * km;
      expect(
        status(reminder(dueOdometerM: 50000 * km, repeatDistanceM: every))
            .stage,
        ReminderStage.overdue,
      );
      expect(
        status(reminder(dueOdometerM: 50500 * km, repeatDistanceM: every))
            .stage,
        ReminderStage.dueSoon,
      );
      expect(
        status(reminder(dueOdometerM: 50501 * km, repeatDistanceM: every))
            .stage,
        ReminderStage.later,
      );
    });

    test('a short interval still warns 200 km ahead', () {
      final s = status(
        reminder(dueOdometerM: 50200 * km, repeatDistanceM: 1000 * km),
      );
      expect(s.stage, ReminderStage.dueSoon);
      expect(s.metresLeft, 200 * km);
    });

    test('with both, the more urgent part wins and is shown first', () {
      final s = status(
        reminder(
          dueDate: DateTime.utc(2027, 6),
          dueOdometerM: 50300 * km,
          repeatDistanceM: 5000 * km,
          repeatDays: 365,
        ),
      );
      expect(s.stage, ReminderStage.dueSoon);
      expect(s.distanceFirst, isTrue);
    });

    test('progress runs from when it was last done', () {
      final s = status(
        reminder(
          dueOdometerM: 52000 * km,
          repeatDistanceM: 5000 * km,
          lastDoneOdometerM: 47000 * km,
        ),
      );
      expect(s.progress, closeTo(0.6, 1e-9));
    });

    test('no odometer yet: a km reminder cannot be judged', () {
      final s = status(reminder(dueOdometerM: 5000 * km), odometerM: null);
      expect(s.stage, ReminderStage.later);
      expect(s.metresLeft, isNull);
    });

    test('switched off, waiting for a date, and finished', () {
      expect(
        status(reminder(dueDate: today, isEnabled: false)).stage,
        ReminderStage.off,
      );
      expect(
        status(reminder(kind: ReminderKind.insurance, repeatDays: 365)).stage,
        ReminderStage.needsDate,
      );
      expect(
        status(reminder(kind: ReminderKind.custom, lastDoneAt: today)).stage,
        ReminderStage.done,
      );
    });
  });

  test('the list is sorted overdue, due soon, later, then the rest', () {
    final rs = [
      reminder(id: 'off', dueDate: today, isEnabled: false),
      reminder(id: 'later', dueDate: DateTime.utc(2027, 3)),
      reminder(id: 'needs', kind: ReminderKind.insurance, repeatDays: 365),
      reminder(id: 'soon-km', dueOdometerM: 50100 * km),
      reminder(id: 'over', dueDate: DateTime.utc(2026, 12, 1)),
      reminder(id: 'soon-date', dueDate: DateTime.utc(2026, 12, 22)),
      reminder(id: 'later-near', dueDate: DateTime.utc(2027, 2)),
    ];
    final sorted = [for (final r in rs) (r, status(r))]
      ..sort(ReminderRules.compare);
    expect(
      [for (final e in sorted) e.$1.id],
      ['over', 'soon-date', 'soon-km', 'later-near', 'later', 'needs', 'off'],
    );
  });

  group('next due after done', () {
    test('an oil change done 300 km late moves the next one 300 km later', () {
      final r = reminder(dueOdometerM: 55000 * km, repeatDistanceM: 5000 * km);
      final next = ReminderRules.nextDue(
        r,
        doneDay: today,
        doneOdometerM: 55300 * km,
      );
      expect(next.dueOdometerM, 60300 * km);
      expect(next.dueDate, isNull);
    });

    test('a yearly renewal counts a year from the day it was done', () {
      final r = reminder(
        kind: ReminderKind.insurance,
        dueDate: DateTime.utc(2026, 12, 1),
        repeatDays: 365,
      );
      final next = ReminderRules.nextDue(
        r,
        doneDay: today,
        doneOdometerM: null,
      );
      expect(next.dueDate, DateTime.utc(2027, 12, 21));
    });

    test('both parts count from when it was done', () {
      final r = reminder(
        kind: ReminderKind.service,
        dueDate: DateTime.utc(2027, 3),
        dueOdometerM: 60000 * km,
        repeatDays: 365,
        repeatDistanceM: 15000 * km,
      );
      final next = ReminderRules.nextDue(
        r,
        doneDay: today,
        doneOdometerM: 58000 * km,
      );
      expect(next.dueDate, DateTime.utc(2027, 12, 21));
      expect(next.dueOdometerM, 73000 * km);
    });

    test('a one-off reminder has nothing more due', () {
      final r = reminder(kind: ReminderKind.custom, dueDate: today);
      expect(
        ReminderRules.nextDue(
          r,
          doneDay: today,
          doneOdometerM: 50000 * km,
        ).isNothing,
        isTrue,
      );
    });

    test('without an odometer, km count on from the old due point', () {
      final r = reminder(dueOdometerM: 55000 * km, repeatDistanceM: 5000 * km);
      expect(
        ReminderRules.nextDue(
          r,
          doneDay: today,
          doneOdometerM: null,
        ).dueOdometerM,
        60000 * km,
      );
    });
  });

  group('presets per vehicle type', () {
    test('electric cars are not offered an oil change', () {
      expect(
        ReminderPresets.kindsFor(
          VehicleType.ev,
          annualTax: ReminderKind.registration,
        ),
        isNot(contains(ReminderKind.oilChange)),
      );
      expect(
        ReminderPresets.kindsFor(
          VehicleType.car,
          annualTax: ReminderKind.tokenTax,
        ),
        containsAllInOrder([ReminderKind.oilChange, ReminderKind.tokenTax]),
      );
    });

    test('a bike changes oil sooner than a car', () {
      expect(
        ReminderPresets.defaultsFor(
          ReminderKind.oilChange,
          VehicleType.bike,
        ).repeatDistanceM,
        1000 * km,
      );
      expect(
        ReminderPresets.defaultsFor(
          ReminderKind.oilChange,
          VehicleType.car,
        ).repeatDistanceM,
        5000 * km,
      );
      expect(
        ReminderPresets.defaultsFor(
          ReminderKind.insurance,
          VehicleType.car,
        ).repeatDays,
        365,
      );
    });
  });
}
