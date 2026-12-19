import 'package:flutter/widgets.dart';

import '../../domain/enums.dart';
import '../../domain/units.dart';
import '../../l10n/gen/app_localizations.dart';

extension L10nContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}

/// Language names are always shown in their own script.
const languageNativeNames = {'en': 'English', 'ur': 'اردو', 'ar': 'العربية'};

extension EnumLabels on AppLocalizations {
  String fuel(FuelType type) => switch (type) {
    FuelType.petrol => fuelPetrol,
    FuelType.diesel => fuelDiesel,
    FuelType.cng => fuelCng,
    FuelType.lpg => fuelLpg,
    FuelType.electric => fuelElectric,
  };

  String vehicleType(VehicleType type) => switch (type) {
    VehicleType.car => vehicleTypeCar,
    VehicleType.bike => vehicleTypeBike,
    VehicleType.ev => vehicleTypeEv,
  };

  String defaultVehicleName(VehicleType type) => switch (type) {
    VehicleType.car => defaultVehicleNameCar,
    VehicleType.bike => defaultVehicleNameBike,
    VehicleType.ev => defaultVehicleNameEv,
  };

  String reminder(ReminderKind kind) => switch (kind) {
    ReminderKind.oilChange => reminderOilChange,
    ReminderKind.service => reminderService,
    ReminderKind.insurance => reminderInsurance,
    ReminderKind.tokenTax => reminderTokenTax,
    ReminderKind.registration => reminderRegistration,
    ReminderKind.custom => reminderService,
  };

  String expenseCategory(ExpenseCategory category) => switch (category) {
    ExpenseCategory.insurance => categoryInsurance,
    ExpenseCategory.tokenTax => categoryTokenTax,
    ExpenseCategory.registration => categoryRegistration,
    ExpenseCategory.challan => categoryChallan,
    ExpenseCategory.toll => categoryToll,
    ExpenseCategory.parking => categoryParking,
    ExpenseCategory.repair => categoryRepair,
    ExpenseCategory.service => categoryService,
    ExpenseCategory.other => categoryOther,
  };

  String energyUnit(EnergyUnit unit) => switch (unit) {
    EnergyUnit.litre => unitLitreShort,
    EnergyUnit.kilogram => unitKgShort,
    EnergyUnit.kilowattHour => unitKwhShort,
  };

  String distanceShort(DistanceUnit unit) =>
      unit == DistanceUnit.km ? unitKmShort : unitMiShort;
}
