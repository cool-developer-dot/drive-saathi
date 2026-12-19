/// One odometer value seen in any log: a fill-up, expense, service or
/// odometer reading.
class OdometerPoint {
  const OdometerPoint({
    required this.at,
    required this.odometerM,
    this.logId,
    this.meterReset = false,
  });

  final DateTime at;
  final int odometerM;

  /// The log this value came from, so an edit can leave it out.
  final String? logId;

  /// The first value on a new or replaced meter.
  final bool meterReset;
}

/// Every odometer value of one vehicle, in time order, split into stretches
/// by meter resets. A replaced meter starts again from a low number, so
/// values from different meters are never compared or subtracted.
class OdometerTimeline {
  OdometerTimeline(Iterable<OdometerPoint> points)
    : points = List<OdometerPoint>.unmodifiable(
        <OdometerPoint>[...points]..sort((a, b) {
          final byTime = a.at.compareTo(b.at);
          return byTime != 0 ? byTime : a.odometerM.compareTo(b.odometerM);
        }),
      );

  /// Oldest first.
  final List<OdometerPoint> points;

  /// How far back the average daily distance looks.
  static const averageWindow = Duration(days: 90);

  /// When the meter in use at [at] was fitted, or null for the first meter.
  DateTime? meterStartAt(DateTime at) {
    DateTime? start;
    for (final point in points) {
      if (point.at.isAfter(at)) break;
      if (point.meterReset) start = point.at;
    }
    return start;
  }

  /// Values on the meter in use at [at], up to and including [at].
  Iterable<OdometerPoint> _sameMeterUpTo(DateTime at, {String? excludeLogId}) {
    final start = meterStartAt(at);
    return points.where(
      (p) =>
          !p.at.isAfter(at) &&
          (start == null || !p.at.isBefore(start)) &&
          (excludeLogId == null || p.logId != excludeLogId),
    );
  }

  /// The odometer now: the highest value since the last meter reset.
  int? get current {
    if (points.isEmpty) return null;
    return highestUpTo(points.last.at);
  }

  /// The highest value on the meter in use at [at], up to that moment.
  /// A new entry at [at] lower than this needs the driver to confirm a
  /// replaced meter. [excludeLogId] leaves out the entry being edited.
  int? highestUpTo(DateTime at, {String? excludeLogId}) {
    int? highest;
    for (final point in _sameMeterUpTo(at, excludeLogId: excludeLogId)) {
      if (highest == null || point.odometerM > highest) {
        highest = point.odometerM;
      }
    }
    return highest;
  }

  /// Average metres driven per day over the [averageWindow] before [now],
  /// on the current meter. Null until two values at least a day apart exist.
  double? dailyDistanceM(DateTime now) {
    final from = now.subtract(averageWindow);
    final recent = _sameMeterUpTo(now).where((p) => !p.at.isBefore(from));
    if (recent.length < 2) return null;
    final first = recent.first;
    final last = recent.last;
    final days =
        last.at.difference(first.at).inMinutes / Duration.minutesPerDay;
    final distance = last.odometerM - first.odometerM;
    if (days < 1 || distance <= 0) return null;
    return distance / days;
  }

  /// What the meter probably shows at [now]: the last value plus the
  /// average daily distance for each full day since. Used to pre-fill forms.
  int? expectedAt(DateTime now) {
    final sameMeter = _sameMeterUpTo(now).toList();
    if (sameMeter.isEmpty) return null;
    var latest = sameMeter.first;
    for (final point in sameMeter) {
      if (point.odometerM >= latest.odometerM) latest = point;
    }
    // A meter never read (only a blank 0 start) has nothing to suggest.
    if (latest.odometerM <= 0) return null;
    final perDay = dailyDistanceM(now);
    if (perDay == null) return latest.odometerM;
    // Whole days only, so the suggestion stays the same all day.
    final days = now.difference(latest.at).inHours ~/ Duration.hoursPerDay;
    if (days <= 0) return latest.odometerM;
    return latest.odometerM + (perDay * days).round();
  }
}
