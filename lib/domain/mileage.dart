import 'enums.dart';

/// The parts of a fill-up that mileage needs.
class FillUp {
  const FillUp({
    required this.id,
    required this.at,
    required this.odometerM,
    required this.fuelType,
    required this.quantityMilli,
    required this.isFullTank,
    this.missedPrevious = false,
  });

  final String id;
  final DateTime at;
  final int odometerM;
  final FuelType fuelType;

  /// Millilitres, grams or watt-hours, per [FuelType.unit].
  final int quantityMilli;
  final bool isFullTank;

  /// The fill-up before this one was never logged.
  final bool missedPrevious;
}

/// Distance driven on the fuel bought between two full tanks.
class MileageInterval {
  const MileageInterval({
    required this.endFillUpId,
    required this.unit,
    required this.distanceM,
    required this.quantityMilli,
  });

  /// The full tank that closes this interval.
  final String endFillUpId;
  final EnergyUnit unit;
  final int distanceM;
  final int quantityMilli;

  /// Kilometres per litre, kg or kWh. Metres per milli-unit is the same
  /// ratio, so no conversion is needed.
  double get kmPerUnit => distanceM / quantityMilli;
}

/// Works mileage out from the logs every time, so editing or deleting an
/// old fill-up can never leave a stale number behind.
///
/// Mileage is only known between two full tanks: the second full tank
/// replaces exactly the fuel used since the first, partial fill-ups in
/// between included. The chain breaks, and no number is shown, when
///  - a fill-up is marked as having a missed one before it,
///  - the meter was replaced in between ([meterResets]),
///  - the fuel unit changes (petrol to CNG in a dual-fuel car), or
///  - the odometer did not go up.
abstract final class Mileage {
  static List<MileageInterval> intervals(
    Iterable<FillUp> fillUps, {
    Iterable<DateTime> meterResets = const [],
  }) {
    final ordered = [...fillUps]
      ..sort((a, b) {
        final byTime = a.at.compareTo(b.at);
        return byTime != 0 ? byTime : a.odometerM.compareTo(b.odometerM);
      });
    final resets = [...meterResets]..sort();

    final result = <MileageInterval>[];
    FillUp? anchor;
    var fuelSince = 0;
    var resetIndex = 0;

    for (final fill in ordered) {
      // A reset on or before this fill-up and after the anchor breaks it.
      var crossedReset = false;
      while (resetIndex < resets.length &&
          !resets[resetIndex].isAfter(fill.at)) {
        crossedReset = true;
        resetIndex++;
      }
      if (crossedReset ||
          fill.missedPrevious ||
          (anchor != null && anchor.fuelType.unit != fill.fuelType.unit)) {
        anchor = null;
        fuelSince = 0;
      }

      if (anchor != null) fuelSince += fill.quantityMilli;

      if (fill.isFullTank) {
        if (anchor != null) {
          final distance = fill.odometerM - anchor.odometerM;
          if (distance > 0 && fuelSince > 0) {
            result.add(
              MileageInterval(
                endFillUpId: fill.id,
                unit: fill.fuelType.unit,
                distanceM: distance,
                quantityMilli: fuelSince,
              ),
            );
          }
        }
        anchor = fill;
        fuelSince = 0;
      }
    }
    return result;
  }

  /// Total distance over total fuel for the intervals in [unit], so long
  /// intervals weigh more than short ones. Null when there are none.
  static double? average(Iterable<MileageInterval> intervals, EnergyUnit unit) {
    var distance = 0;
    var quantity = 0;
    for (final interval in intervals) {
      if (interval.unit != unit) continue;
      distance += interval.distanceM;
      quantity += interval.quantityMilli;
    }
    return quantity == 0 ? null : distance / quantity;
  }
}
