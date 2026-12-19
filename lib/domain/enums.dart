// Enum values are stored in SQLite by name. Never rename or remove a value:
// add new ones at the end and write a migration if one must go.

enum VehicleType { car, bike, ev }

enum FuelType { petrol, diesel, cng, lpg, electric }

enum ExpenseCategory {
  insurance,
  tokenTax,
  registration,
  challan,
  toll,
  parking,
  repair,
  service,
  other,
}

enum ServiceKind { oilChange, generalService, tyres, battery, brakes, other }

enum ReminderKind {
  oilChange,
  service,
  insurance,
  tokenTax,
  registration,
  custom,
}

/// The physical unit a fuel is bought in. Quantities are stored in milli-units
/// of this unit: millilitres, grams or watt-hours.
enum EnergyUnit { litre, kilogram, kilowattHour }

extension FuelTypeUnit on FuelType {
  EnergyUnit get unit => switch (this) {
    FuelType.petrol || FuelType.diesel || FuelType.lpg => EnergyUnit.litre,
    FuelType.cng => EnergyUnit.kilogram,
    FuelType.electric => EnergyUnit.kilowattHour,
  };
}

extension VehicleTypeFuels on VehicleType {
  /// Fuels this vehicle type can use, limited to those sold in [available].
  List<FuelType> fuelsFrom(List<FuelType> available) {
    final allowed = switch (this) {
      VehicleType.car => const [
        FuelType.petrol,
        FuelType.diesel,
        FuelType.cng,
        FuelType.lpg,
      ],
      VehicleType.bike => const [FuelType.petrol],
      VehicleType.ev => const [FuelType.electric],
    };
    final result = allowed.where(available.contains).toList();
    return result.isEmpty ? [allowed.first] : result;
  }
}
