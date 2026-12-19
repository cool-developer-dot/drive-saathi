import 'dart:math' as math;

import 'enums.dart';

/// A reminder's saved facts, as plain values.
class ReminderInfo {
  const ReminderInfo({
    required this.id,
    required this.vehicleId,
    required this.kind,
    required this.createdAt,
    this.customTitle,
    this.dueDate,
    this.dueOdometerM,
    this.repeatDays,
    this.repeatDistanceM,
    this.isEnabled = true,
    this.lastDoneAt,
    this.lastDoneOdometerM,
  });

  final String id;
  final String vehicleId;
  final ReminderKind kind;
  final DateTime createdAt;
  final String? customTitle;

  /// A calendar day: midnight UTC, of which only year, month and day count.
  final DateTime? dueDate;
  final int? dueOdometerM;
  final int? repeatDays;
  final int? repeatDistanceM;
  final bool isEnabled;

  /// The calendar day it was last done, kept like [dueDate].
  final DateTime? lastDoneAt;
  final int? lastDoneOdometerM;

  bool get hasDate => dueDate != null;
  bool get hasDistance => dueOdometerM != null;
}

/// Where a reminder stands today. The list shows them in this order.
enum ReminderStage {
  /// Saved at onboarding with no date yet (insurance, tax): ask for it.
  needsDate,
  overdue,
  dueSoon,
  later,

  /// A one-off reminder that was done and has nothing more due.
  done,

  /// Switched off: no alerts.
  off,
}

class ReminderStatus {
  const ReminderStatus({
    required this.stage,
    this.daysLeft,
    this.metresLeft,
    this.progress = 0,
    this.daysToGo = double.infinity,
    this.distanceFirst = false,
  });

  final ReminderStage stage;

  /// Calendar days until the due date; negative when overdue.
  final int? daysLeft;

  /// Metres until the due odometer; zero or less once reached.
  final int? metresLeft;

  /// How far from the last time it was done to the due point, 0 to 1.
  final double progress;

  /// Rough days until due, to sort date and km reminders together.
  final double daysToGo;

  bool get isDue =>
      stage == ReminderStage.overdue ||
      stage == ReminderStage.dueSoon ||
      stage == ReminderStage.later;

  /// Whether the km part comes before the date part, so a small card
  /// shows "In 320 km" rather than "In 40 days".
  final bool distanceFirst;
}

/// The next due date and km after marking a reminder as done.
class NextDue {
  const NextDue({this.dueDate, this.dueOdometerM});

  final DateTime? dueDate;
  final int? dueOdometerM;

  bool get isNothing => dueDate == null && dueOdometerM == null;
}

abstract final class ReminderRules {
  /// Date reminders are "due soon" this many days ahead.
  static const dueSoonDays = 14;

  /// When daily driving is unknown, km are turned into days at this rate,
  /// only to sort the list.
  static const fallbackDailyM = 30 * 1000;

  /// Distance reminders are "due soon" within a tenth of their interval,
  /// but never less than 200 km; one-off ones within 500 km.
  static int dueSoonMetres(int? repeatDistanceM) => repeatDistanceM == null
      ? 500 * 1000
      : math.max(repeatDistanceM ~/ 10, 200 * 1000);

  /// The local calendar day of [local] as midnight UTC, the form due dates
  /// are kept in.
  static DateTime day(DateTime local) =>
      DateTime.utc(local.year, local.month, local.day);

  /// [today] is the local date as [day] gives it. [odometerM] is the
  /// vehicle's odometer now, null if never read. [dailyM] is the average
  /// distance driven per day, if known.
  static ReminderStatus statusOf(
    ReminderInfo r, {
    required DateTime today,
    required int? odometerM,
    double? dailyM,
  }) {
    if (!r.isEnabled) return const ReminderStatus(stage: ReminderStage.off);
    if (!r.hasDate && !r.hasDistance) {
      final done =
          r.repeatDays == null &&
          r.repeatDistanceM == null &&
          r.lastDoneAt != null;
      return ReminderStatus(
        stage: done ? ReminderStage.done : ReminderStage.needsDate,
      );
    }

    var stage = ReminderStage.later;
    int? daysLeft;
    int? metresLeft;
    var progress = 0.0;
    var daysToGo = double.infinity;
    var distanceFirst = false;

    if (r.dueDate case final due?) {
      daysLeft = due.difference(today).inDays;
      final dateStage = daysLeft < 0
          ? ReminderStage.overdue
          : daysLeft <= dueSoonDays
          ? ReminderStage.dueSoon
          : ReminderStage.later;
      stage = _worse(stage, dateStage);
      daysToGo = daysLeft.toDouble();
      final start =
          r.lastDoneAt ??
          (r.repeatDays != null
              ? due.subtract(Duration(days: r.repeatDays!))
              : day(r.createdAt));
      final span = due.difference(start).inDays;
      progress = span <= 0 ? 1 : today.difference(start).inDays / span;
    }

    if (r.dueOdometerM case final dueAt?) {
      final start =
          r.lastDoneOdometerM ??
          (r.repeatDistanceM != null ? dueAt - r.repeatDistanceM! : null);
      final ahead = dueSoonMetres(r.repeatDistanceM);
      if (odometerM != null) {
        metresLeft = dueAt - odometerM;
        final kmStage = metresLeft <= 0
            ? ReminderStage.overdue
            : metresLeft <= ahead
            ? ReminderStage.dueSoon
            : ReminderStage.later;
        stage = _worse(stage, kmStage);
        final days = metresLeft / (dailyM ?? fallbackDailyM);
        if (days < daysToGo || daysLeft == null) {
          daysToGo = days;
          distanceFirst = true;
        }
        final kmProgress = start == null || dueAt <= start
            ? (metresLeft <= ahead ? 0.9 : 0.5)
            : (odometerM - start) / (dueAt - start);
        progress = math.max(progress, kmProgress);
      }
    }

    return ReminderStatus(
      stage: stage,
      daysLeft: daysLeft,
      metresLeft: metresLeft,
      progress: progress.clamp(0, 1).toDouble(),
      daysToGo: daysToGo,
      distanceFirst: distanceFirst,
    );
  }

  static ReminderStage _worse(ReminderStage a, ReminderStage b) =>
      a.index < b.index ? a : b;

  /// Most urgent first: overdue, then due soon, then later; then the
  /// ones that need a date, are done, or are off.
  static int compare(
    (ReminderInfo, ReminderStatus) a,
    (ReminderInfo, ReminderStatus) b,
  ) {
    int rank(ReminderStage s) => switch (s) {
      ReminderStage.overdue => 0,
      ReminderStage.dueSoon => 1,
      ReminderStage.later => 2,
      ReminderStage.needsDate => 3,
      ReminderStage.done => 4,
      ReminderStage.off => 5,
    };
    final byStage = rank(a.$2.stage).compareTo(rank(b.$2.stage));
    if (byStage != 0) return byStage;
    final byTime = a.$2.daysToGo.compareTo(b.$2.daysToGo);
    if (byTime != 0) return byTime;
    return a.$1.createdAt.compareTo(b.$1.createdAt);
  }

  /// What is due next after the work was done on [doneDay] (a local date as
  /// [day] gives it) at [doneOdometerM].
  ///
  /// Repeating parts count from when it was done, not from the old due
  /// point: an oil change done 300 km late moves the next one 300 km later.
  /// One-off parts are finished and cleared. Without an odometer, a
  /// repeating km part counts on from its old due point instead.
  static NextDue nextDue(
    ReminderInfo r, {
    required DateTime doneDay,
    required int? doneOdometerM,
  }) {
    DateTime? date;
    if (r.repeatDays case final every?) {
      date = doneDay.add(Duration(days: every));
    }
    int? km;
    if (r.repeatDistanceM case final every?) {
      final from = doneOdometerM ?? r.dueOdometerM;
      if (from != null) km = from + every;
    }
    return NextDue(dueDate: date, dueOdometerM: km);
  }
}
