enum DistanceUnit { km, mi }

/// How fuel efficiency is shown. Values are always stored as metric
/// (km per litre, kg or kWh) and converted only for display.
enum EfficiencyUnit { kmPerLitre, litresPer100Km, mpgUs, mpgUk }

enum DigitStyle { western, arabicIndic }

abstract final class UnitConversions {
  static const double kmPerMile = 1.609344;
  static const double mpgUsPerKmPerLitre = 2.352145833;
  static const double mpgUkPerKmPerLitre = 2.824809363;

  static double kmToDisplay(double km, DistanceUnit unit) =>
      unit == DistanceUnit.km ? km : km / kmPerMile;

  static double displayToKm(double value, DistanceUnit unit) =>
      unit == DistanceUnit.km ? value : value * kmPerMile;

  /// Converts km per litre into the chosen display unit.
  static double efficiencyToDisplay(double kmPerLitre, EfficiencyUnit unit) {
    return switch (unit) {
      EfficiencyUnit.kmPerLitre => kmPerLitre,
      EfficiencyUnit.litresPer100Km => kmPerLitre == 0 ? 0 : 100 / kmPerLitre,
      EfficiencyUnit.mpgUs => kmPerLitre * mpgUsPerKmPerLitre,
      EfficiencyUnit.mpgUk => kmPerLitre * mpgUkPerKmPerLitre,
    };
  }

  static List<EfficiencyUnit> efficiencyUnitsFor(DistanceUnit distance) =>
      distance == DistanceUnit.km
      ? const [EfficiencyUnit.kmPerLitre, EfficiencyUnit.litresPer100Km]
      : const [EfficiencyUnit.mpgUs, EfficiencyUnit.mpgUk];
}
