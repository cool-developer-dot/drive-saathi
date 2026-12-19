import 'local_calendar.dart';
import 'reminders.dart';

/// Which alert of a reminder this is. Each has its own notification id.
enum AlertKind { weekBefore, dayBefore, kmReached }

/// The local time of day date alerts arrive at.
class AlertTime {
  const AlertTime(this.hour, [this.minute = 0]);

  static const standard = AlertTime(9);

  final int hour;
  final int minute;

  /// "HH:MM", or null when not a valid time.
  static AlertTime? tryParse(String? text) {
    final parts = text?.split(':');
    if (parts == null || parts.length != 2) return null;
    final h = int.tryParse(parts[0]);
    final m = int.tryParse(parts[1]);
    if (h == null || m == null || h < 0 || h > 23 || m < 0 || m > 59) {
      return null;
    }
    return AlertTime(h, m);
  }

  @override
  String toString() =>
      '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';
}

class PlannedAlert {
  const PlannedAlert({
    required this.reminder,
    required this.kind,
    this.atUtc,
    this.daysBefore = 0,
  });

  final ReminderInfo reminder;
  final AlertKind kind;

  /// When it fires; null for one shown at once.
  final DateTime? atUtc;

  /// Days from the alert to the due date: 7, 1, or for a dev preview the
  /// days left now.
  final int daysBefore;

  int get id => AlertPlanner.notificationId(reminder.id, kind);
}

/// Works out which alerts each reminder gets. Pure: the caller loads the
/// live reminders (deleted ones are never passed in) and shows the result.
abstract final class AlertPlanner {
  /// Date alerts go out this many days before the due date.
  static const daysAhead = [7, 1];

  /// Alerts 7 days and 1 day before each enabled reminder's due date, at
  /// [time] on the phone's clock, for the ones still ahead of [nowUtc].
  static List<PlannedAlert> dateAlerts(
    Iterable<ReminderInfo> reminders, {
    required DateTime nowUtc,
    required LocalCalendar calendar,
    AlertTime time = AlertTime.standard,
  }) {
    final result = <PlannedAlert>[];
    for (final r in reminders) {
      final due = r.dueDate;
      if (!r.isEnabled || due == null) continue;
      for (final days in daysAhead) {
        final at = calendar.instant(
          due.year,
          due.month,
          due.day - days,
          time.hour,
          time.minute,
        );
        if (!at.isAfter(nowUtc)) continue;
        result.add(
          PlannedAlert(
            reminder: r,
            kind: days == 1 ? AlertKind.dayBefore : AlertKind.weekBefore,
            atUtc: at,
            daysBefore: days,
          ),
        );
      }
    }
    result.sort((a, b) => a.atUtc!.compareTo(b.atUtc!));
    return result;
  }

  /// Enabled km reminders whose vehicle has reached the due odometer, and
  /// that have not had this alert yet for this due value.
  /// [alerted] maps a reminder id to the due odometer last alerted.
  static List<PlannedAlert> kmReached(
    Iterable<ReminderInfo> reminders, {
    required Map<String, int?> odometers,
    required Map<String, int> alerted,
  }) => [
    for (final r in reminders)
      if (r.isEnabled &&
          r.dueOdometerM != null &&
          (odometers[r.vehicleId] ?? 0) >= r.dueOdometerM! &&
          alerted[r.id] != r.dueOdometerM)
        PlannedAlert(reminder: r, kind: AlertKind.kmReached),
  ];

  /// For the dev "Run reminder check now" button: the alert each enabled
  /// date reminder due within a week would get, shown at once so it can be
  /// checked on a phone without waiting for the alert time.
  static List<PlannedAlert> upcomingDatePreviews(
    Iterable<ReminderInfo> reminders, {
    required DateTime nowUtc,
    required LocalCalendar calendar,
  }) {
    final today = calendar.dayOf(nowUtc);
    return [
      for (final r in reminders)
        if (r.isEnabled && r.dueDate != null)
          if (r.dueDate!.difference(today).inDays case final left
              when left >= 0 && left <= daysAhead.first)
            PlannedAlert(
              reminder: r,
              kind: left <= 1 ? AlertKind.dayBefore : AlertKind.weekBefore,
              daysBefore: left,
            ),
    ];
  }

  /// A stable id per reminder and alert, so planning again replaces
  /// alerts instead of adding copies.
  static int notificationId(String reminderId, AlertKind kind) {
    var hash = 0x811c9dc5;
    for (final unit in reminderId.codeUnits) {
      hash = ((hash ^ unit) * 0x01000193) & 0xffffffff;
    }
    return (hash & 0x0fffffff) * 4 + kind.index;
  }
}
