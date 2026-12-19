import 'package:timezone/timezone.dart' as tz;

/// A calendar month, such as December 2026.
class MonthKey implements Comparable<MonthKey> {
  const MonthKey(this.year, this.month) : assert(month >= 1 && month <= 12);

  factory MonthKey.ofIndex(int index) => MonthKey(index ~/ 12, index % 12 + 1);

  /// The month a wall-clock date falls in.
  factory MonthKey.of(DateTime wallClock) =>
      MonthKey(wallClock.year, wallClock.month);

  final int year;
  final int month;

  /// Months since year 0, so months can be counted and compared.
  int get index => year * 12 + month - 1;

  MonthKey plus(int months) => MonthKey.ofIndex(index + months);

  /// The first day of the month, for formatting its name.
  DateTime get firstDay => DateTime(year, month);

  bool isAfter(MonthKey other) => index > other.index;
  bool isBefore(MonthKey other) => index < other.index;

  @override
  int compareTo(MonthKey other) => index.compareTo(other.index);

  @override
  bool operator ==(Object other) =>
      other is MonthKey && other.year == year && other.month == month;

  @override
  int get hashCode => index;

  @override
  String toString() => '$year-${month.toString().padLeft(2, '0')}';
}

/// Turns the UTC times the app stores into the days and months the driver
/// sees on their phone. Totals group by local month: a fill-up at 1 am on
/// 1 November in Karachi is November's, though it was still October in UTC.
abstract class LocalCalendar {
  const LocalCalendar();

  /// The wall-clock time in this calendar's zone at [utc]. Only the fields
  /// (year, month, day, hour, ...) of the result count, not its zone flag.
  DateTime wallClock(DateTime utc);

  /// The moment the wall clock in this zone shows the given time.
  DateTime instant(
    int year,
    int month,
    int day, [
    int hour = 0,
    int minute = 0,
  ]);

  MonthKey monthOf(DateTime utc) => MonthKey.of(wallClock(utc));

  /// The local calendar day of [utc], as a date with no time.
  DateTime dayOf(DateTime utc) {
    final local = wallClock(utc);
    return DateTime.utc(local.year, local.month, local.day);
  }
}

/// The phone's own time zone.
class DeviceCalendar extends LocalCalendar {
  const DeviceCalendar();

  @override
  DateTime wallClock(DateTime utc) => utc.toLocal();

  @override
  DateTime instant(
    int year,
    int month,
    int day, [
    int hour = 0,
    int minute = 0,
  ]) => DateTime(year, month, day, hour, minute).toUtc();
}

/// A named zone from the time zone database, for tests that check month
/// edges in Karachi, Dubai and London whatever zone the computer is in.
class ZoneCalendar extends LocalCalendar {
  const ZoneCalendar(this.location);

  final tz.Location location;

  @override
  DateTime wallClock(DateTime utc) {
    final t = tz.TZDateTime.from(utc, location);
    return DateTime.utc(
      t.year,
      t.month,
      t.day,
      t.hour,
      t.minute,
      t.second,
      t.millisecond,
    );
  }

  @override
  DateTime instant(
    int year,
    int month,
    int day, [
    int hour = 0,
    int minute = 0,
  ]) => tz.TZDateTime(location, year, month, day, hour, minute).toUtc();
}
