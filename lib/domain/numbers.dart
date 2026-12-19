import 'dart:math' as math;

import 'enums.dart';
import 'local_calendar.dart';
import 'mileage.dart';
import 'odometer_timeline.dart';

/// Where a cost came from.
enum CostSource { fuel, expense, service }

/// How spending is grouped in charts and the Reports donut.
enum SpendGroup {
  fuel,
  maintenance,
  insurance,
  taxes,
  tollsParking,
  fines,
  other;

  static SpendGroup of(CostSource source, ExpenseCategory? category) =>
      switch (source) {
        CostSource.fuel => fuel,
        CostSource.service => maintenance,
        CostSource.expense => switch (category ?? ExpenseCategory.other) {
          ExpenseCategory.service || ExpenseCategory.repair => maintenance,
          ExpenseCategory.insurance => insurance,
          ExpenseCategory.tokenTax || ExpenseCategory.registration => taxes,
          ExpenseCategory.toll || ExpenseCategory.parking => tollsParking,
          ExpenseCategory.challan => fines,
          ExpenseCategory.other => other,
        },
      };
}

/// One amount paid: a fill-up, an expense, or a service with a cost.
class CostRecord {
  const CostRecord({
    required this.id,
    required this.vehicleId,
    required this.at,
    required this.amountMinor,
    required this.currency,
    required this.source,
    this.category,
  });

  final String id;
  final String vehicleId;

  /// Stored in UTC.
  final DateTime at;

  /// In the minor units of [currency], such as paisa or fils.
  final int amountMinor;
  final String currency;
  final CostSource source;

  /// Only for expenses.
  final ExpenseCategory? category;

  SpendGroup get group => SpendGroup.of(source, category);
  bool get isFuel => source == CostSource.fuel;
}

/// Everything the numbers are worked out from: the live logs of the live
/// vehicles, as plain values. Nothing derived is stored anywhere; it is all
/// worked out again from these each time.
class Ledger {
  Ledger({
    required this.vehicleIds,
    required this.costs,
    required this.fillUps,
    required this.odometer,
    this.primaryUnits = const {},
  });

  static final empty = Ledger(
    vehicleIds: const [],
    costs: const [],
    fillUps: const {},
    odometer: const {},
  );

  final List<String> vehicleIds;
  final List<CostRecord> costs;

  /// Per vehicle.
  final Map<String, List<FillUp>> fillUps;

  /// Every odometer value of each vehicle, from every kind of log,
  /// meter resets included.
  final Map<String, List<OdometerPoint>> odometer;

  /// The unit each vehicle's main fuel is bought in.
  final Map<String, EnergyUnit> primaryUnits;
}

/// Spending in one period, in the current currency only.
class PeriodTotals {
  const PeriodTotals({
    required this.byGroup,
    required this.excludedCount,
    required this.recordCount,
  });

  /// Minor units per group; groups with nothing spent are left out.
  final Map<SpendGroup, int> byGroup;

  /// Records in another currency, left out of every sum.
  final int excludedCount;

  /// Records that were counted.
  final int recordCount;

  int get fuelMinor => byGroup[SpendGroup.fuel] ?? 0;
  int get totalMinor => byGroup.values.fold(0, (a, b) => a + b);
  int get otherMinor => totalMinor - fuelMinor;
}

/// Fuel efficiency over some fill-ups: distance over fuel, both summed, so
/// long stretches weigh more than short ones.
class Efficiency {
  const Efficiency({
    required this.unit,
    required this.distanceM,
    required this.quantityMilli,
  });

  final EnergyUnit unit;
  final int distanceM;
  final int quantityMilli;

  /// Km per litre, kg or kWh.
  double get kmPerUnit => distanceM / quantityMilli;
}

/// Spending per month for the stacked bar chart.
class MonthTotals {
  const MonthTotals(this.month, this.totals);

  final MonthKey month;
  final PeriodTotals totals;
}

/// The only place totals, cost per km and mileage are worked out. The
/// dashboard and Reports both read from here, so they always agree.
///
/// Periods are whole local months, [from] to [to] inclusive; null means no
/// limit on that side. A null vehicle means every vehicle.
class Numbers {
  Numbers(this.ledger, {required this.currency, required this.calendar});

  final Ledger ledger;

  /// Only records in this currency are added up (the app has no exchange
  /// rates offline); the rest are counted in [PeriodTotals.excludedCount].
  final String currency;
  final LocalCalendar calendar;

  late final Set<String> _live = ledger.vehicleIds.toSet();

  late final Map<String, MonthKey> _monthOfCost = {
    for (final c in ledger.costs) c.id: calendar.monthOf(c.at),
  };

  bool _inPeriod(MonthKey month, MonthKey? from, MonthKey? to) =>
      (from == null || !month.isBefore(from)) &&
      (to == null || !month.isAfter(to));

  Iterable<String> _vehicles(String? vehicleId) =>
      vehicleId == null ? ledger.vehicleIds : [vehicleId];

  // Spending ------------------------------------------------------------------

  PeriodTotals totals({String? vehicleId, MonthKey? from, MonthKey? to}) {
    final byGroup = <SpendGroup, int>{};
    var excluded = 0;
    var counted = 0;
    for (final cost in ledger.costs) {
      if (vehicleId != null && cost.vehicleId != vehicleId) continue;
      if (!_live.contains(cost.vehicleId)) continue;
      if (!_inPeriod(_monthOfCost[cost.id]!, from, to)) continue;
      if (cost.currency != currency) {
        if (cost.amountMinor != 0) excluded++;
        continue;
      }
      counted++;
      if (cost.amountMinor == 0) continue;
      byGroup.update(
        cost.group,
        (sum) => sum + cost.amountMinor,
        ifAbsent: () => cost.amountMinor,
      );
    }
    return PeriodTotals(
      byGroup: byGroup,
      excludedCount: excluded,
      recordCount: counted,
    );
  }

  PeriodTotals month(MonthKey month, {String? vehicleId}) =>
      totals(vehicleId: vehicleId, from: month, to: month);

  PeriodTotals year(int year, {String? vehicleId}) => totals(
    vehicleId: vehicleId,
    from: MonthKey(year, 1),
    to: MonthKey(year, 12),
  );

  /// [count] months ending with [last], oldest first.
  List<MonthTotals> monthly({
    String? vehicleId,
    required MonthKey last,
    int count = 6,
  }) => [
    for (var i = count - 1; i >= 0; i--)
      MonthTotals(last.plus(-i), month(last.plus(-i), vehicleId: vehicleId)),
  ];

  /// Years with any record, newest first.
  List<int> years({String? vehicleId}) {
    final result = <int>{};
    for (final cost in ledger.costs) {
      if (vehicleId != null && cost.vehicleId != vehicleId) continue;
      if (!_live.contains(cost.vehicleId)) continue;
      result.add(_monthOfCost[cost.id]!.year);
    }
    return result.toList()..sort((a, b) => b.compareTo(a));
  }

  // Distance -------------------------------------------------------------------

  /// Metres driven, per local month, for one vehicle.
  ///
  /// The odometer is split into stretches at each meter reset, so values
  /// from different meters are never subtracted. Within a stretch the
  /// reading only counts when it beats the highest so far, and the gain is
  /// put in the month of the reading that made it. A meter that was never
  /// read (a blank 0 when the vehicle was added) is left out.
  Map<MonthKey, int> monthlyDistance(String vehicleId) {
    final points = [
      ...?ledger.odometer[vehicleId]?.where(
        (p) => p.odometerM > 0 || p.meterReset,
      ),
    ];
    final ordered = OdometerTimeline(points).points;
    final result = <MonthKey, int>{};
    int? highest;
    for (final point in ordered) {
      if (point.meterReset || highest == null) {
        highest = point.odometerM;
        continue;
      }
      if (point.odometerM > highest) {
        final month = calendar.monthOf(point.at);
        result[month] = (result[month] ?? 0) + point.odometerM - highest;
        highest = point.odometerM;
      }
    }
    return result;
  }

  /// Average metres driven per day over the last [days] days before
  /// [nowUtc], or null with less than a week of readings. Only used to
  /// sort km reminders among date reminders.
  double? dailyDistanceM(String vehicleId, DateTime nowUtc, {int days = 90}) {
    final since = nowUtc.subtract(Duration(days: days));
    final points = [
      ...?ledger.odometer[vehicleId]?.where(
        (p) => !p.at.isBefore(since) && (p.odometerM > 0 || p.meterReset),
      ),
    ];
    final ordered = OdometerTimeline(points).points;
    if (ordered.length < 2) return null;
    final span = ordered.last.at.difference(ordered.first.at).inHours / 24;
    if (span < 7) return null;
    var gained = 0;
    int? highest;
    for (final p in ordered) {
      if (p.meterReset || highest == null) {
        highest = p.odometerM;
      } else if (p.odometerM > highest) {
        gained += p.odometerM - highest;
        highest = p.odometerM;
      }
    }
    return gained <= 0 ? null : gained / span;
  }

  int distanceM({String? vehicleId, MonthKey? from, MonthKey? to}) {
    var total = 0;
    for (final id in _vehicles(vehicleId)) {
      monthlyDistance(id).forEach((month, metres) {
        if (_inPeriod(month, from, to)) total += metres;
      });
    }
    return total;
  }

  /// Spending in the current currency per km driven, in minor units, or
  /// null when no distance was driven in the period.
  double? costPerKmMinor({String? vehicleId, MonthKey? from, MonthKey? to}) {
    final metres = distanceM(vehicleId: vehicleId, from: from, to: to);
    if (metres <= 0) return null;
    final spent = totals(vehicleId: vehicleId, from: from, to: to).totalMinor;
    return spent / (metres / 1000);
  }

  // Mileage --------------------------------------------------------------------

  /// Mileage intervals of one vehicle, each closed by a full tank.
  List<MileageInterval> intervals(String vehicleId) => Mileage.intervals(
    ledger.fillUps[vehicleId] ?? const [],
    meterResets: [
      for (final p in ledger.odometer[vehicleId] ?? const <OdometerPoint>[])
        if (p.meterReset) p.at,
    ],
  );

  /// Efficiency in [unit] from intervals whose closing full tank falls in
  /// the period. Without [unit], each vehicle's main fuel unit. Null when
  /// no interval qualifies, such as before the second full tank.
  Efficiency? efficiency({
    String? vehicleId,
    MonthKey? from,
    MonthKey? to,
    EnergyUnit? unit,
  }) {
    final wanted = unit ?? _unitFor(vehicleId);
    var distance = 0;
    var quantity = 0;
    for (final id in _vehicles(vehicleId)) {
      final closedAt = {
        for (final f in ledger.fillUps[id] ?? const <FillUp>[]) f.id: f.at,
      };
      for (final interval in intervals(id)) {
        if (interval.unit != wanted) continue;
        final month = calendar.monthOf(closedAt[interval.endFillUpId]!);
        if (!_inPeriod(month, from, to)) continue;
        distance += interval.distanceM;
        quantity += interval.quantityMilli;
      }
    }
    if (quantity == 0) return null;
    return Efficiency(
      unit: wanted,
      distanceM: distance,
      quantityMilli: quantity,
    );
  }

  EnergyUnit _unitFor(String? vehicleId) {
    if (vehicleId != null) {
      return ledger.primaryUnits[vehicleId] ?? EnergyUnit.litre;
    }
    // Across vehicles: the unit most of them run on.
    final counts = <EnergyUnit, int>{};
    for (final id in ledger.vehicleIds) {
      final unit = ledger.primaryUnits[id] ?? EnergyUnit.litre;
      counts[unit] = (counts[unit] ?? 0) + 1;
    }
    if (counts.isEmpty) return EnergyUnit.litre;
    return counts.entries.reduce((a, b) => b.value > a.value ? b : a).key;
  }

  /// Fill-ups logged for the vehicle (or all vehicles).
  int fillUpCount({String? vehicleId}) =>
      _vehicles(vehicleId)
          .fold(0, (sum, id) => sum + (ledger.fillUps[id]?.length ?? 0));

  /// Full tanks logged, to say how many more mileage needs.
  int fullTankCount({String? vehicleId}) => _vehicles(vehicleId).fold(
    0,
    (sum, id) =>
        sum + (ledger.fillUps[id]?.where((f) => f.isFullTank).length ?? 0),
  );

  /// The latest month with a record, or null with none.
  MonthKey? lastActiveMonth({String? vehicleId}) {
    MonthKey? latest;
    for (final cost in ledger.costs) {
      if (vehicleId != null && cost.vehicleId != vehicleId) continue;
      final month = _monthOfCost[cost.id]!;
      if (latest == null || month.isAfter(latest)) latest = month;
    }
    return latest;
  }

  /// The highest spending in any of [months], for chart scales.
  static int maxTotal(Iterable<MonthTotals> months) =>
      months.fold(0, (m, e) => math.max(m, e.totals.totalMinor));
}
