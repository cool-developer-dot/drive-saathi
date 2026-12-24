import 'enums.dart';

/// A rough idea of the monthly fuel cost, for a driver who has not logged
/// anything yet. Built on typical driving, not on this driver's, and the
/// screen says so. It disappears with the first fill-up.
class FirstEstimate {
  const FirstEstimate({
    required this.costMinor,
    required this.kmPerMonth,
    required this.kmPerUnit,
    required this.unit,
  });

  final int costMinor;
  final int kmPerMonth;
  final double kmPerUnit;
  final EnergyUnit unit;

  static const _carKm = 1000;
  static const _bikeKm = 800;

  /// Everyday mileage of an ordinary small vehicle in city traffic.
  static double _kmPerUnit(VehicleType type, FuelType fuel) => switch (fuel) {
    _ when type == VehicleType.bike => 45,
    FuelType.petrol => 12,
    FuelType.diesel => 13,
    FuelType.lpg => 10,
    FuelType.cng => 14,
    FuelType.electric => 6.5,
  };

  static FirstEstimate of({
    required VehicleType type,
    required FuelType fuel,
    required int priceMilli,
    required int minorPerMajor,
  }) {
    final km = type == VehicleType.bike ? _bikeKm : _carKm;
    final perUnit = _kmPerUnit(type, fuel);
    final major = km / perUnit * priceMilli / 1000;
    return FirstEstimate(
      costMinor: (_twoDigits(major) * minorPerMajor).round(),
      kmPerMonth: km,
      kmPerUnit: perUnit,
      unit: fuel.unit,
    );
  }

  /// 22,741 becomes 23,000: more digits would promise more than we know.
  static double _twoDigits(double value) {
    if (value <= 0) return 0;
    var step = 1.0;
    while (value / step >= 100) {
      step *= 10;
    }
    while (value / step < 10) {
      step /= 10;
    }
    return (value / step).roundToDouble() * step;
  }
}
