import 'package:flutter/widgets.dart';

import '../../domain/country/country_profile.dart';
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

  String country(CountryProfile country) => switch (country.code) {
    'PK' => countryPk,
    'AE' => countryAe,
    'SA' => countrySa,
    'QA' => countryQa,
    'KW' => countryKw,
    'OM' => countryOm,
    'BH' => countryBh,
    'GB' => countryGb,
    'US' => countryUs,
    'CA' => countryCa,
    'AU' => countryAu,
    'DE' => countryDe,
    'FR' => countryFr,
    'IT' => countryIt,
    'ES' => countryEs,
    'NL' => countryNl,
    'IE' => countryIe,
    _ => throw ArgumentError.value(country.code, 'country'),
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
    ReminderKind.custom => reminderCustom,
  };

  /// The category's name in words that fit the driver's country.
  String expenseCategory(
    ExpenseCategory category, {
    required ExpenseNaming naming,
  }) {
    final pakistan = naming == ExpenseNaming.pakistan;
    return switch (category) {
      ExpenseCategory.insurance => categoryInsurance,
      ExpenseCategory.tokenTax => pakistan ? categoryTokenTax : categoryRoadTax,
      ExpenseCategory.registration => categoryRegistration,
      ExpenseCategory.challan =>
        pakistan ? categoryChallan : categoryTrafficFine,
      ExpenseCategory.toll => pakistan ? categoryToll : categoryTollPlain,
      ExpenseCategory.parking => categoryParking,
      ExpenseCategory.repair => categoryRepair,
      ExpenseCategory.service => categoryService,
      ExpenseCategory.other => categoryOther,
    };
  }

  String serviceKind(ServiceKind kind) => switch (kind) {
    ServiceKind.oilChange => serviceOilChange,
    ServiceKind.generalService => serviceGeneral,
    ServiceKind.tyres => serviceTyres,
    ServiceKind.battery => serviceBattery,
    ServiceKind.brakes => serviceBrakes,
    ServiceKind.other => serviceOther,
  };

  String energyUnit(EnergyUnit unit) => switch (unit) {
    EnergyUnit.litre => unitLitreShort,
    EnergyUnit.kilogram => unitKgShort,
    EnergyUnit.kilowattHour => unitKwhShort,
  };

  String distanceShort(DistanceUnit unit) =>
      unit == DistanceUnit.km ? unitKmShort : unitMiShort;
}
