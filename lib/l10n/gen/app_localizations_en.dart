// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'DriveSaathi';

  @override
  String get navHome => 'Home';

  @override
  String get navHistory => 'History';

  @override
  String get navReports => 'Reports';

  @override
  String get navReminders => 'Reminders';

  @override
  String get navVehicles => 'Vehicles';

  @override
  String get navSettings => 'Settings';

  @override
  String get quickLogTitle => 'Quick log';

  @override
  String get actionContinue => 'Continue';

  @override
  String get actionBack => 'Back';

  @override
  String get actionChange => 'Change';

  @override
  String get actionStart => 'Start';

  @override
  String get actionSave => 'Save';

  @override
  String get actionSeeAll => 'See all';

  @override
  String get actionClose => 'Close';

  @override
  String stepOf(int current, int total) {
    return 'Step $current of $total';
  }

  @override
  String get onboardingLanguageTitle => 'Choose your language';

  @override
  String get onboardingLanguageBody =>
      'You can change this any time in Settings.';

  @override
  String get onboardingRegionTitle => 'Confirm your region';

  @override
  String get onboardingRegionAskTitle => 'Where do you drive?';

  @override
  String get regionSourceSim => 'Detected from your SIM card';

  @override
  String get regionSourceNetwork => 'Detected from your mobile network';

  @override
  String get regionSourceRoaming =>
      'Your SIM and network are from different countries.';

  @override
  String get regionSourceTimeZone => 'Best guess. Please check it\'s right.';

  @override
  String get regionSourceUnknown => 'This sets your currency and units.';

  @override
  String get fieldCountry => 'Country';

  @override
  String get countryPlaceholder => 'Choose your country';

  @override
  String get fieldCurrency => 'Currency';

  @override
  String get fieldDistanceUnit => 'Distance';

  @override
  String get fieldEfficiencyUnit => 'Mileage shown as';

  @override
  String get unitKilometres => 'Kilometres';

  @override
  String get unitMiles => 'Miles';

  @override
  String get onboardingVehicleTitle => 'Add your first vehicle';

  @override
  String get onboardingVehicleBody =>
      'Costs and reminders start from here. You can add more later.';

  @override
  String get vehicleTypeCar => 'Car';

  @override
  String get vehicleTypeBike => 'Bike';

  @override
  String get vehicleTypeEv => 'EV';

  @override
  String get defaultVehicleNameCar => 'My car';

  @override
  String get defaultVehicleNameBike => 'My bike';

  @override
  String get defaultVehicleNameEv => 'My EV';

  @override
  String get fieldVehicleName => 'Name';

  @override
  String get fieldVehicleNameHint => 'e.g. Honda City';

  @override
  String get fieldPlate => 'Number plate (optional)';

  @override
  String get fieldFuelType => 'Fuel';

  @override
  String get fieldOdometer => 'Odometer reading';

  @override
  String get fieldOdometerHint => 'What the meter shows now';

  @override
  String get suggestedRemindersTitle => 'Turn on suggested reminders';

  @override
  String get suggestedRemindersBody =>
      'Oil change, insurance and token tax, with alerts before they are due.';

  @override
  String get fuelPetrol => 'Petrol';

  @override
  String get fuelDiesel => 'Diesel';

  @override
  String get fuelCng => 'CNG';

  @override
  String get fuelLpg => 'LPG';

  @override
  String get fuelElectric => 'Electric';

  @override
  String get unitLitreShort => 'L';

  @override
  String get unitKgShort => 'kg';

  @override
  String get unitKwhShort => 'kWh';

  @override
  String get unitKmShort => 'km';

  @override
  String get unitMiShort => 'mi';

  @override
  String get dashboardSpentThisMonth => 'Spent this month';

  @override
  String dashboardVsLastMonth(String change) {
    return '$change vs last month';
  }

  @override
  String statCostPerDistance(String unit) {
    return 'Cost per $unit';
  }

  @override
  String get statEfficiency => 'Mileage';

  @override
  String get dueNextTitle => 'Due next';

  @override
  String get reminderOilChange => 'Oil change';

  @override
  String get reminderService => 'Service';

  @override
  String get reminderInsurance => 'Insurance';

  @override
  String get reminderTokenTax => 'Token tax';

  @override
  String get reminderRegistration => 'Registration';

  @override
  String dueInDistance(String distance) {
    return 'In $distance';
  }

  @override
  String dueInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'In $days days',
      one: 'Tomorrow',
      zero: 'Due today',
    );
    return '$_temp0';
  }

  @override
  String get dueOverdue => 'Overdue';

  @override
  String get quickFuel => 'Fuel';

  @override
  String get quickExpense => 'Expense';

  @override
  String get quickService => 'Service';

  @override
  String get quickOdometer => 'Odometer';

  @override
  String get spendingTitle => 'Last 6 months';

  @override
  String get legendFuel => 'Fuel';

  @override
  String get legendOther => 'Other costs';

  @override
  String get recentActivityTitle => 'Recent activity';

  @override
  String fuelPriceToday(String fuel, String price) {
    return '$fuel today: $price';
  }

  @override
  String get sampleDataBadge => 'Sample data';

  @override
  String get emptyDashboardTitle => 'Log your first fill-up';

  @override
  String get emptyDashboardBody =>
      'Your real mileage and cost per km appear after two full tanks.';

  @override
  String get addFuelTitle => 'Add fuel';

  @override
  String get fieldAmountPaid => 'Amount paid';

  @override
  String fieldPricePerUnit(String unit) {
    return 'Price per $unit';
  }

  @override
  String get fieldQuantity => 'Quantity';

  @override
  String get fullTankTitle => 'Full tank';

  @override
  String get fullTankBody =>
      'Turn on when you fill to the top. Mileage is worked out between full tanks.';

  @override
  String get fuelSaved => 'Fill-up saved';

  @override
  String get amountRequired => 'Enter the amount paid';

  @override
  String comingSoon(int week) {
    return 'Coming in Week $week';
  }

  @override
  String get placeholderBody =>
      'This screen is being built. Your data is safe on this phone.';

  @override
  String get categoryInsurance => 'Insurance';

  @override
  String get categoryTokenTax => 'Token tax';

  @override
  String get categoryRegistration => 'Registration';

  @override
  String get categoryChallan => 'Challan';

  @override
  String get categoryToll => 'M-Tag / toll';

  @override
  String get categoryParking => 'Parking';

  @override
  String get categoryRepair => 'Repair';

  @override
  String get categoryService => 'Service';

  @override
  String get categoryOther => 'Other';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsTheme => 'Theme';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get settingsDigits => 'Digits';

  @override
  String get digitsWestern => 'Western (123)';

  @override
  String get digitsArabicIndic => 'Arabic-Indic (١٢٣)';

  @override
  String get settingsReduceTransparency => 'Reduce transparency';

  @override
  String get settingsReduceTransparencyBody =>
      'Use solid surfaces instead of frosted glass.';

  @override
  String get settingsRegion => 'Region and units';

  @override
  String get calculatedLabel => 'Calculated';

  @override
  String get quantityRequired => 'Enter the price or the quantity';

  @override
  String get fieldOdometerOptional => 'Odometer (optional)';

  @override
  String get noVehicle => 'Add a vehicle first';

  @override
  String get settingsGallery => 'Component gallery';

  @override
  String get settingsGalleryBody => 'Developer build only';
}
