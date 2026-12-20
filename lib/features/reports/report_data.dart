import '../../domain/enums.dart';
import '../../domain/local_calendar.dart';
import '../../domain/numbers.dart';

/// The periods Reports can show.
enum ReportPeriod { last6Months, last12Months, thisYear, lastYear }

/// A run of whole local months, first and last included.
class ReportRange {
  const ReportRange(this.from, this.to);

  factory ReportRange.of(ReportPeriod period, MonthKey thisMonth) =>
      switch (period) {
        ReportPeriod.last6Months => ReportRange(thisMonth.plus(-5), thisMonth),
        ReportPeriod.last12Months => ReportRange(
          thisMonth.plus(-11),
          thisMonth,
        ),
        ReportPeriod.thisYear => ReportRange(
          MonthKey(thisMonth.year, 1),
          thisMonth,
        ),
        ReportPeriod.lastYear => ReportRange(
          MonthKey(thisMonth.year - 1, 1),
          MonthKey(thisMonth.year - 1, 12),
        ),
      };

  final MonthKey from;
  final MonthKey to;

  List<MonthKey> get months => [
    for (var i = from.index; i <= to.index; i++) MonthKey.ofIndex(i),
  ];
}

/// The donut's slices. Only three colours (and grey) stay distinct for
/// colour-blind readers in every pairing, so the small groups share one.
enum ReportSlice {
  fuel,
  maintenance,
  insuranceTax,
  other;

  static ReportSlice of(SpendGroup group) => switch (group) {
    SpendGroup.fuel => fuel,
    SpendGroup.maintenance => maintenance,
    SpendGroup.insurance || SpendGroup.taxes => insuranceTax,
    SpendGroup.tollsParking || SpendGroup.fines || SpendGroup.other => other,
  };
}

class YearRow {
  const YearRow(this.year, this.totals, this.costPerKmMinor);

  final int year;
  final PeriodTotals totals;
  final double? costPerKmMinor;
}

/// Everything Reports shows for one vehicle (or all) and one period, worked
/// out from the logs by [Numbers] each time.
class ReportData {
  ReportData(this.numbers, {this.vehicleId, required this.range});

  final Numbers numbers;
  final String? vehicleId;
  final ReportRange range;

  late final PeriodTotals totals = numbers.totals(
    vehicleId: vehicleId,
    from: range.from,
    to: range.to,
  );

  late final Map<ReportSlice, int> slices = () {
    final result = {for (final s in ReportSlice.values) s: 0};
    totals.byGroup.forEach((group, minor) {
      final slice = ReportSlice.of(group);
      result[slice] = result[slice]! + minor;
    });
    return result;
  }();

  late final List<MonthTotals> months = [
    for (final m in range.months)
      MonthTotals(m, numbers.month(m, vehicleId: vehicleId)),
  ];

  late final int distanceM = numbers.distanceM(
    vehicleId: vehicleId,
    from: range.from,
    to: range.to,
  );

  late final double? costPerKmMinor = numbers.costPerKmMinor(
    vehicleId: vehicleId,
    from: range.from,
    to: range.to,
  );

  late final Efficiency? efficiency = numbers.efficiency(
    vehicleId: vehicleId,
    from: range.from,
    to: range.to,
  );

  /// Cost per km for each month; null where nothing was driven.
  late final List<double?> costPerKmByMonth = [
    for (final m in range.months)
      numbers.costPerKmMinor(vehicleId: vehicleId, from: m, to: m),
  ];

  /// Mileage for each month in the period's unit; null where no full tank
  /// closed an interval.
  late final List<Efficiency?> efficiencyByMonth = [
    for (final m in range.months)
      efficiency == null
          ? null
          : numbers.efficiency(
              vehicleId: vehicleId,
              from: m,
              to: m,
              unit: efficiency!.unit,
            ),
  ];

  /// Every year with a cost, newest first.
  late final List<YearRow> years = [
    for (final y in numbers.years(vehicleId: vehicleId))
      YearRow(
        y,
        numbers.year(y, vehicleId: vehicleId),
        numbers.costPerKmMinor(
          vehicleId: vehicleId,
          from: MonthKey(y, 1),
          to: MonthKey(y, 12),
        ),
      ),
  ];

  EnergyUnit? get efficiencyUnit => efficiency?.unit;
}
