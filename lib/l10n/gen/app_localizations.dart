import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';
import 'app_localizations_ur.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
    Locale('ur'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'DriveSaathi'**
  String get appTitle;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get navHistory;

  /// No description provided for @navReports.
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get navReports;

  /// No description provided for @navReminders.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get navReminders;

  /// No description provided for @navVehicles.
  ///
  /// In en, this message translates to:
  /// **'Vehicles'**
  String get navVehicles;

  /// No description provided for @quickLogTitle.
  ///
  /// In en, this message translates to:
  /// **'Quick log'**
  String get quickLogTitle;

  /// No description provided for @actionContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get actionContinue;

  /// No description provided for @actionBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get actionBack;

  /// No description provided for @actionChange.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get actionChange;

  /// No description provided for @actionStart.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get actionStart;

  /// No description provided for @actionSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get actionSave;

  /// No description provided for @actionSeeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get actionSeeAll;

  /// No description provided for @actionClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get actionClose;

  /// No description provided for @stepOf.
  ///
  /// In en, this message translates to:
  /// **'Step {current} of {total}'**
  String stepOf(int current, int total);

  /// No description provided for @onboardingLanguageTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose your language'**
  String get onboardingLanguageTitle;

  /// No description provided for @onboardingLanguageBody.
  ///
  /// In en, this message translates to:
  /// **'You can change this any time in Settings.'**
  String get onboardingLanguageBody;

  /// No description provided for @onboardingRegionTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm your region'**
  String get onboardingRegionTitle;

  /// No description provided for @onboardingRegionAskTitle.
  ///
  /// In en, this message translates to:
  /// **'Where do you drive?'**
  String get onboardingRegionAskTitle;

  /// No description provided for @regionSourceSim.
  ///
  /// In en, this message translates to:
  /// **'Detected from your SIM card'**
  String get regionSourceSim;

  /// No description provided for @regionSourceNetwork.
  ///
  /// In en, this message translates to:
  /// **'Detected from your mobile network'**
  String get regionSourceNetwork;

  /// No description provided for @regionSourceRoaming.
  ///
  /// In en, this message translates to:
  /// **'Your SIM and network are from different countries.'**
  String get regionSourceRoaming;

  /// No description provided for @regionSourceTimeZone.
  ///
  /// In en, this message translates to:
  /// **'Best guess. Please check it\'s right.'**
  String get regionSourceTimeZone;

  /// No description provided for @regionSourceUnknown.
  ///
  /// In en, this message translates to:
  /// **'This sets your currency and units.'**
  String get regionSourceUnknown;

  /// No description provided for @fieldCountry.
  ///
  /// In en, this message translates to:
  /// **'Country'**
  String get fieldCountry;

  /// No description provided for @countryPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Choose your country'**
  String get countryPlaceholder;

  /// No description provided for @fieldCurrency.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get fieldCurrency;

  /// No description provided for @fieldDistanceUnit.
  ///
  /// In en, this message translates to:
  /// **'Distance'**
  String get fieldDistanceUnit;

  /// No description provided for @fieldEfficiencyUnit.
  ///
  /// In en, this message translates to:
  /// **'Mileage shown as'**
  String get fieldEfficiencyUnit;

  /// No description provided for @unitKilometres.
  ///
  /// In en, this message translates to:
  /// **'Kilometres'**
  String get unitKilometres;

  /// No description provided for @unitMiles.
  ///
  /// In en, this message translates to:
  /// **'Miles'**
  String get unitMiles;

  /// No description provided for @onboardingVehicleTitle.
  ///
  /// In en, this message translates to:
  /// **'Add your first vehicle'**
  String get onboardingVehicleTitle;

  /// No description provided for @onboardingVehicleBody.
  ///
  /// In en, this message translates to:
  /// **'Costs and reminders start from here. You can add more later.'**
  String get onboardingVehicleBody;

  /// No description provided for @vehicleTypeCar.
  ///
  /// In en, this message translates to:
  /// **'Car'**
  String get vehicleTypeCar;

  /// No description provided for @vehicleTypeBike.
  ///
  /// In en, this message translates to:
  /// **'Bike'**
  String get vehicleTypeBike;

  /// No description provided for @vehicleTypeEv.
  ///
  /// In en, this message translates to:
  /// **'EV'**
  String get vehicleTypeEv;

  /// No description provided for @defaultVehicleNameCar.
  ///
  /// In en, this message translates to:
  /// **'My car'**
  String get defaultVehicleNameCar;

  /// No description provided for @defaultVehicleNameBike.
  ///
  /// In en, this message translates to:
  /// **'My bike'**
  String get defaultVehicleNameBike;

  /// No description provided for @defaultVehicleNameEv.
  ///
  /// In en, this message translates to:
  /// **'My EV'**
  String get defaultVehicleNameEv;

  /// No description provided for @fieldVehicleName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get fieldVehicleName;

  /// No description provided for @fieldVehicleNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Honda City'**
  String get fieldVehicleNameHint;

  /// No description provided for @fieldPlate.
  ///
  /// In en, this message translates to:
  /// **'Number plate (optional)'**
  String get fieldPlate;

  /// No description provided for @fieldFuelType.
  ///
  /// In en, this message translates to:
  /// **'Fuel'**
  String get fieldFuelType;

  /// No description provided for @fieldOdometer.
  ///
  /// In en, this message translates to:
  /// **'Odometer reading'**
  String get fieldOdometer;

  /// No description provided for @fieldOdometerHint.
  ///
  /// In en, this message translates to:
  /// **'What the meter shows now'**
  String get fieldOdometerHint;

  /// No description provided for @suggestedRemindersTitle.
  ///
  /// In en, this message translates to:
  /// **'Turn on suggested reminders'**
  String get suggestedRemindersTitle;

  /// No description provided for @suggestedRemindersBody.
  ///
  /// In en, this message translates to:
  /// **'Oil change, insurance and token tax, with alerts before they are due.'**
  String get suggestedRemindersBody;

  /// No description provided for @fuelPetrol.
  ///
  /// In en, this message translates to:
  /// **'Petrol'**
  String get fuelPetrol;

  /// No description provided for @fuelDiesel.
  ///
  /// In en, this message translates to:
  /// **'Diesel'**
  String get fuelDiesel;

  /// No description provided for @fuelCng.
  ///
  /// In en, this message translates to:
  /// **'CNG'**
  String get fuelCng;

  /// No description provided for @fuelLpg.
  ///
  /// In en, this message translates to:
  /// **'LPG'**
  String get fuelLpg;

  /// No description provided for @fuelElectric.
  ///
  /// In en, this message translates to:
  /// **'Electric'**
  String get fuelElectric;

  /// No description provided for @unitLitreShort.
  ///
  /// In en, this message translates to:
  /// **'L'**
  String get unitLitreShort;

  /// No description provided for @unitKgShort.
  ///
  /// In en, this message translates to:
  /// **'kg'**
  String get unitKgShort;

  /// No description provided for @unitKwhShort.
  ///
  /// In en, this message translates to:
  /// **'kWh'**
  String get unitKwhShort;

  /// No description provided for @unitKmShort.
  ///
  /// In en, this message translates to:
  /// **'km'**
  String get unitKmShort;

  /// No description provided for @unitMiShort.
  ///
  /// In en, this message translates to:
  /// **'mi'**
  String get unitMiShort;

  /// No description provided for @dashboardSpentThisMonth.
  ///
  /// In en, this message translates to:
  /// **'Spent this month'**
  String get dashboardSpentThisMonth;

  /// No description provided for @dashboardVsLastMonth.
  ///
  /// In en, this message translates to:
  /// **'{change} vs last month'**
  String dashboardVsLastMonth(String change);

  /// No description provided for @statCostPerDistance.
  ///
  /// In en, this message translates to:
  /// **'Cost per {unit}'**
  String statCostPerDistance(String unit);

  /// No description provided for @statEfficiency.
  ///
  /// In en, this message translates to:
  /// **'Mileage'**
  String get statEfficiency;

  /// No description provided for @dueNextTitle.
  ///
  /// In en, this message translates to:
  /// **'Due next'**
  String get dueNextTitle;

  /// No description provided for @reminderOilChange.
  ///
  /// In en, this message translates to:
  /// **'Oil change'**
  String get reminderOilChange;

  /// No description provided for @reminderService.
  ///
  /// In en, this message translates to:
  /// **'Service'**
  String get reminderService;

  /// No description provided for @reminderInsurance.
  ///
  /// In en, this message translates to:
  /// **'Insurance'**
  String get reminderInsurance;

  /// No description provided for @reminderTokenTax.
  ///
  /// In en, this message translates to:
  /// **'Token tax'**
  String get reminderTokenTax;

  /// No description provided for @reminderRegistration.
  ///
  /// In en, this message translates to:
  /// **'Registration'**
  String get reminderRegistration;

  /// No description provided for @dueInDistance.
  ///
  /// In en, this message translates to:
  /// **'In {distance}'**
  String dueInDistance(String distance);

  /// No description provided for @dueInDays.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =0{Due today} =1{Tomorrow} other{In {days} days}}'**
  String dueInDays(int days);

  /// No description provided for @dueOverdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get dueOverdue;

  /// No description provided for @quickFuel.
  ///
  /// In en, this message translates to:
  /// **'Fuel'**
  String get quickFuel;

  /// No description provided for @quickExpense.
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get quickExpense;

  /// No description provided for @quickService.
  ///
  /// In en, this message translates to:
  /// **'Service'**
  String get quickService;

  /// No description provided for @quickOdometer.
  ///
  /// In en, this message translates to:
  /// **'Odometer'**
  String get quickOdometer;

  /// No description provided for @spendingTitle.
  ///
  /// In en, this message translates to:
  /// **'Last 6 months'**
  String get spendingTitle;

  /// No description provided for @legendFuel.
  ///
  /// In en, this message translates to:
  /// **'Fuel'**
  String get legendFuel;

  /// No description provided for @legendOther.
  ///
  /// In en, this message translates to:
  /// **'Other costs'**
  String get legendOther;

  /// No description provided for @recentActivityTitle.
  ///
  /// In en, this message translates to:
  /// **'Recent activity'**
  String get recentActivityTitle;

  /// No description provided for @emptyDashboardTitle.
  ///
  /// In en, this message translates to:
  /// **'Log your first fill-up'**
  String get emptyDashboardTitle;

  /// No description provided for @emptyDashboardBody.
  ///
  /// In en, this message translates to:
  /// **'Your real mileage and cost per km appear after two full tanks.'**
  String get emptyDashboardBody;

  /// No description provided for @addFuelTitle.
  ///
  /// In en, this message translates to:
  /// **'Add fuel'**
  String get addFuelTitle;

  /// No description provided for @fieldAmountPaid.
  ///
  /// In en, this message translates to:
  /// **'Amount paid'**
  String get fieldAmountPaid;

  /// No description provided for @fieldPricePerUnit.
  ///
  /// In en, this message translates to:
  /// **'Price per {unit}'**
  String fieldPricePerUnit(String unit);

  /// No description provided for @fieldQuantity.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get fieldQuantity;

  /// No description provided for @fullTankTitle.
  ///
  /// In en, this message translates to:
  /// **'Full tank'**
  String get fullTankTitle;

  /// No description provided for @fullTankBody.
  ///
  /// In en, this message translates to:
  /// **'Turn on when you fill to the top. Mileage is worked out between full tanks.'**
  String get fullTankBody;

  /// No description provided for @fuelSaved.
  ///
  /// In en, this message translates to:
  /// **'Fill-up saved'**
  String get fuelSaved;

  /// No description provided for @amountRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter the amount paid'**
  String get amountRequired;

  /// No description provided for @comingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming in Week {week}'**
  String comingSoon(int week);

  /// No description provided for @placeholderBody.
  ///
  /// In en, this message translates to:
  /// **'This screen is being built. Your data is safe on this phone.'**
  String get placeholderBody;

  /// No description provided for @categoryInsurance.
  ///
  /// In en, this message translates to:
  /// **'Insurance'**
  String get categoryInsurance;

  /// No description provided for @categoryTokenTax.
  ///
  /// In en, this message translates to:
  /// **'Token tax'**
  String get categoryTokenTax;

  /// No description provided for @categoryRegistration.
  ///
  /// In en, this message translates to:
  /// **'Registration'**
  String get categoryRegistration;

  /// No description provided for @categoryChallan.
  ///
  /// In en, this message translates to:
  /// **'Challan'**
  String get categoryChallan;

  /// No description provided for @categoryToll.
  ///
  /// In en, this message translates to:
  /// **'M-Tag / toll'**
  String get categoryToll;

  /// No description provided for @categoryParking.
  ///
  /// In en, this message translates to:
  /// **'Parking'**
  String get categoryParking;

  /// No description provided for @categoryRepair.
  ///
  /// In en, this message translates to:
  /// **'Repair'**
  String get categoryRepair;

  /// No description provided for @categoryService.
  ///
  /// In en, this message translates to:
  /// **'Service'**
  String get categoryService;

  /// No description provided for @categoryOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get categoryOther;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// No description provided for @settingsTheme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get settingsTheme;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @settingsDigits.
  ///
  /// In en, this message translates to:
  /// **'Digits'**
  String get settingsDigits;

  /// No description provided for @digitsWestern.
  ///
  /// In en, this message translates to:
  /// **'Western (123)'**
  String get digitsWestern;

  /// No description provided for @digitsArabicIndic.
  ///
  /// In en, this message translates to:
  /// **'Arabic-Indic (١٢٣)'**
  String get digitsArabicIndic;

  /// No description provided for @settingsReduceTransparency.
  ///
  /// In en, this message translates to:
  /// **'Reduce transparency'**
  String get settingsReduceTransparency;

  /// No description provided for @settingsReduceTransparencyBody.
  ///
  /// In en, this message translates to:
  /// **'Use solid surfaces instead of frosted glass.'**
  String get settingsReduceTransparencyBody;

  /// No description provided for @settingsRegion.
  ///
  /// In en, this message translates to:
  /// **'Region and units'**
  String get settingsRegion;

  /// No description provided for @calculatedLabel.
  ///
  /// In en, this message translates to:
  /// **'Calculated'**
  String get calculatedLabel;

  /// No description provided for @quantityRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter the price or the quantity'**
  String get quantityRequired;

  /// No description provided for @fieldOdometerOptional.
  ///
  /// In en, this message translates to:
  /// **'Odometer (optional)'**
  String get fieldOdometerOptional;

  /// No description provided for @noVehicle.
  ///
  /// In en, this message translates to:
  /// **'Add a vehicle first'**
  String get noVehicle;

  /// No description provided for @settingsGallery.
  ///
  /// In en, this message translates to:
  /// **'Component gallery'**
  String get settingsGallery;

  /// No description provided for @settingsGalleryBody.
  ///
  /// In en, this message translates to:
  /// **'Developer build only'**
  String get settingsGalleryBody;

  /// No description provided for @actionEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get actionEdit;

  /// No description provided for @actionDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get actionDelete;

  /// No description provided for @actionCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get actionCancel;

  /// No description provided for @actionUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get actionUndo;

  /// No description provided for @actionAddVehicle.
  ///
  /// In en, this message translates to:
  /// **'Add vehicle'**
  String get actionAddVehicle;

  /// No description provided for @actionUseVehicle.
  ///
  /// In en, this message translates to:
  /// **'Use this vehicle'**
  String get actionUseVehicle;

  /// No description provided for @actionManageVehicles.
  ///
  /// In en, this message translates to:
  /// **'Manage vehicles'**
  String get actionManageVehicles;

  /// No description provided for @actionClearFilters.
  ///
  /// In en, this message translates to:
  /// **'Clear filters'**
  String get actionClearFilters;

  /// No description provided for @actionFixReading.
  ///
  /// In en, this message translates to:
  /// **'Fix reading'**
  String get actionFixReading;

  /// No description provided for @actionMeterReplaced.
  ///
  /// In en, this message translates to:
  /// **'Meter replaced'**
  String get actionMeterReplaced;

  /// No description provided for @changesSaved.
  ///
  /// In en, this message translates to:
  /// **'Changes saved'**
  String get changesSaved;

  /// No description provided for @vehiclesEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No vehicles yet'**
  String get vehiclesEmptyTitle;

  /// No description provided for @vehiclesEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Add your car or bike to start logging fuel and costs.'**
  String get vehiclesEmptyBody;

  /// No description provided for @addVehicleTitle.
  ///
  /// In en, this message translates to:
  /// **'Add vehicle'**
  String get addVehicleTitle;

  /// No description provided for @editVehicleTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit vehicle'**
  String get editVehicleTitle;

  /// No description provided for @vehicleInUse.
  ///
  /// In en, this message translates to:
  /// **'In use'**
  String get vehicleInUse;

  /// No description provided for @vehicleSaved.
  ///
  /// In en, this message translates to:
  /// **'Vehicle saved'**
  String get vehicleSaved;

  /// No description provided for @vehicleDeleted.
  ///
  /// In en, this message translates to:
  /// **'Vehicle deleted'**
  String get vehicleDeleted;

  /// No description provided for @deleteVehicleTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete {name}?'**
  String deleteVehicleTitle(String name);

  /// No description provided for @deleteVehicleBody.
  ///
  /// In en, this message translates to:
  /// **'Its fuel, expense and service logs are hidden too. You can undo this for a few seconds.'**
  String get deleteVehicleBody;

  /// No description provided for @vehicleLimitTitle.
  ///
  /// In en, this message translates to:
  /// **'Vehicle limit reached'**
  String get vehicleLimitTitle;

  /// No description provided for @vehicleLimitBody.
  ///
  /// In en, this message translates to:
  /// **'The free plan includes up to {count} vehicles.'**
  String vehicleLimitBody(int count);

  /// No description provided for @switchVehicleTitle.
  ///
  /// In en, this message translates to:
  /// **'Switch vehicle'**
  String get switchVehicleTitle;

  /// No description provided for @editFuelTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit fill-up'**
  String get editFuelTitle;

  /// No description provided for @missedFillTitle.
  ///
  /// In en, this message translates to:
  /// **'Missed a fill-up before this'**
  String get missedFillTitle;

  /// No description provided for @missedFillBody.
  ///
  /// In en, this message translates to:
  /// **'Mileage starts again from the next full tank.'**
  String get missedFillBody;

  /// No description provided for @estimatedLabel.
  ///
  /// In en, this message translates to:
  /// **'Estimated'**
  String get estimatedLabel;

  /// No description provided for @fieldDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get fieldDate;

  /// No description provided for @dateToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get dateToday;

  /// No description provided for @meterLowerTitle.
  ///
  /// In en, this message translates to:
  /// **'Lower than the last reading'**
  String get meterLowerTitle;

  /// No description provided for @meterLowerBody.
  ///
  /// In en, this message translates to:
  /// **'The last reading was {previous}. If the meter was replaced, a new count starts here and mileage won\'t span the change.'**
  String meterLowerBody(String previous);

  /// No description provided for @meterReplacedTag.
  ///
  /// In en, this message translates to:
  /// **'New meter'**
  String get meterReplacedTag;

  /// No description provided for @addExpenseTitle.
  ///
  /// In en, this message translates to:
  /// **'Add expense'**
  String get addExpenseTitle;

  /// No description provided for @editExpenseTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit expense'**
  String get editExpenseTitle;

  /// No description provided for @fieldCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get fieldCategory;

  /// No description provided for @fieldAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get fieldAmount;

  /// No description provided for @fieldNote.
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get fieldNote;

  /// No description provided for @expenseSaved.
  ///
  /// In en, this message translates to:
  /// **'Expense saved'**
  String get expenseSaved;

  /// No description provided for @categoryRoadTax.
  ///
  /// In en, this message translates to:
  /// **'Road tax'**
  String get categoryRoadTax;

  /// No description provided for @categoryTrafficFine.
  ///
  /// In en, this message translates to:
  /// **'Traffic fine'**
  String get categoryTrafficFine;

  /// No description provided for @categoryTollPlain.
  ///
  /// In en, this message translates to:
  /// **'Toll'**
  String get categoryTollPlain;

  /// No description provided for @addServiceTitle.
  ///
  /// In en, this message translates to:
  /// **'Add service'**
  String get addServiceTitle;

  /// No description provided for @editServiceTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit service'**
  String get editServiceTitle;

  /// No description provided for @fieldServiceKind.
  ///
  /// In en, this message translates to:
  /// **'What was done'**
  String get fieldServiceKind;

  /// No description provided for @serviceOilChange.
  ///
  /// In en, this message translates to:
  /// **'Oil change'**
  String get serviceOilChange;

  /// No description provided for @serviceGeneral.
  ///
  /// In en, this message translates to:
  /// **'General service'**
  String get serviceGeneral;

  /// No description provided for @serviceTyres.
  ///
  /// In en, this message translates to:
  /// **'Tyres'**
  String get serviceTyres;

  /// No description provided for @serviceBattery.
  ///
  /// In en, this message translates to:
  /// **'Battery'**
  String get serviceBattery;

  /// No description provided for @serviceBrakes.
  ///
  /// In en, this message translates to:
  /// **'Brakes'**
  String get serviceBrakes;

  /// No description provided for @serviceOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get serviceOther;

  /// No description provided for @fieldCostOptional.
  ///
  /// In en, this message translates to:
  /// **'Cost (optional)'**
  String get fieldCostOptional;

  /// No description provided for @serviceSaved.
  ///
  /// In en, this message translates to:
  /// **'Service saved'**
  String get serviceSaved;

  /// No description provided for @addOdometerTitle.
  ///
  /// In en, this message translates to:
  /// **'Odometer reading'**
  String get addOdometerTitle;

  /// No description provided for @editOdometerTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit reading'**
  String get editOdometerTitle;

  /// No description provided for @odometerSaved.
  ///
  /// In en, this message translates to:
  /// **'Reading saved'**
  String get odometerSaved;

  /// No description provided for @odometerRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter the reading'**
  String get odometerRequired;

  /// No description provided for @historyEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing logged yet'**
  String get historyEmptyTitle;

  /// No description provided for @historyEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Fill-ups, expenses and services you log show up here.'**
  String get historyEmptyBody;

  /// No description provided for @historyNoMatchTitle.
  ///
  /// In en, this message translates to:
  /// **'No matching logs'**
  String get historyNoMatchTitle;

  /// No description provided for @historyNoMatchBody.
  ///
  /// In en, this message translates to:
  /// **'Try another type or vehicle.'**
  String get historyNoMatchBody;

  /// No description provided for @filterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filterAll;

  /// No description provided for @filterExpenses.
  ///
  /// In en, this message translates to:
  /// **'Expenses'**
  String get filterExpenses;

  /// No description provided for @allVehicles.
  ///
  /// In en, this message translates to:
  /// **'All vehicles'**
  String get allVehicles;

  /// No description provided for @logDeleted.
  ///
  /// In en, this message translates to:
  /// **'Entry deleted'**
  String get logDeleted;

  /// No description provided for @partialFill.
  ///
  /// In en, this message translates to:
  /// **'Partial'**
  String get partialFill;

  /// No description provided for @fieldStartingOdometer.
  ///
  /// In en, this message translates to:
  /// **'Odometer when added'**
  String get fieldStartingOdometer;

  /// No description provided for @dashboardMileageNeedsFull.
  ///
  /// In en, this message translates to:
  /// **'Fill the tank to full to start tracking mileage.'**
  String get dashboardMileageNeedsFull;

  /// No description provided for @dashboardMileageAfterNextFull.
  ///
  /// In en, this message translates to:
  /// **'Mileage appears after your next full tank.'**
  String get dashboardMileageAfterNextFull;

  /// No description provided for @excludedRecords.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 record in another currency is not counted} other{{count} records in other currencies are not counted}}'**
  String excludedRecords(int count);

  /// No description provided for @valueUnknown.
  ///
  /// In en, this message translates to:
  /// **'—'**
  String get valueUnknown;

  /// No description provided for @reminderCustom.
  ///
  /// In en, this message translates to:
  /// **'Reminder'**
  String get reminderCustom;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en', 'ur'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
    case 'ur':
      return AppLocalizationsUr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
