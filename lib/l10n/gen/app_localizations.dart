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

  /// No description provided for @settingsCrashReports.
  ///
  /// In en, this message translates to:
  /// **'Send crash reports'**
  String get settingsCrashReports;

  /// No description provided for @settingsCrashReportsBody.
  ///
  /// In en, this message translates to:
  /// **'Shows us where the app failed. Never your vehicles, plates, amounts or notes.'**
  String get settingsCrashReportsBody;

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

  /// No description provided for @remindersEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No reminders yet'**
  String get remindersEmptyTitle;

  /// No description provided for @remindersEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Add oil changes, insurance and tax dates. DriveSaathi will remind you in time.'**
  String get remindersEmptyBody;

  /// No description provided for @actionAddReminder.
  ///
  /// In en, this message translates to:
  /// **'Add reminder'**
  String get actionAddReminder;

  /// No description provided for @addReminderTitle.
  ///
  /// In en, this message translates to:
  /// **'New reminder'**
  String get addReminderTitle;

  /// No description provided for @editReminderTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit reminder'**
  String get editReminderTitle;

  /// No description provided for @fieldReminderKind.
  ///
  /// In en, this message translates to:
  /// **'Remind me about'**
  String get fieldReminderKind;

  /// No description provided for @fieldReminderName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get fieldReminderName;

  /// No description provided for @fieldReminderNameHint.
  ///
  /// In en, this message translates to:
  /// **'For example, car wash'**
  String get fieldReminderNameHint;

  /// No description provided for @fieldTrackBy.
  ///
  /// In en, this message translates to:
  /// **'Remind me by'**
  String get fieldTrackBy;

  /// No description provided for @trackByDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get trackByDate;

  /// No description provided for @trackByDistance.
  ///
  /// In en, this message translates to:
  /// **'Distance'**
  String get trackByDistance;

  /// No description provided for @trackByBoth.
  ///
  /// In en, this message translates to:
  /// **'Both'**
  String get trackByBoth;

  /// No description provided for @fieldDueDate.
  ///
  /// In en, this message translates to:
  /// **'Due date'**
  String get fieldDueDate;

  /// No description provided for @fieldDueOdometer.
  ///
  /// In en, this message translates to:
  /// **'Due at odometer'**
  String get fieldDueOdometer;

  /// No description provided for @fieldRepeats.
  ///
  /// In en, this message translates to:
  /// **'Repeats'**
  String get fieldRepeats;

  /// No description provided for @repeatOnce.
  ///
  /// In en, this message translates to:
  /// **'Once'**
  String get repeatOnce;

  /// No description provided for @repeatEveryMonths.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Every month} other{Every {count} months}}'**
  String repeatEveryMonths(int count);

  /// No description provided for @repeatEveryYear.
  ///
  /// In en, this message translates to:
  /// **'Every year'**
  String get repeatEveryYear;

  /// No description provided for @repeatEveryDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Every day} other{Every {count} days}}'**
  String repeatEveryDays(int count);

  /// No description provided for @fieldRepeatDistance.
  ///
  /// In en, this message translates to:
  /// **'Repeat every (optional)'**
  String get fieldRepeatDistance;

  /// No description provided for @fieldReminderOn.
  ///
  /// In en, this message translates to:
  /// **'Alerts on'**
  String get fieldReminderOn;

  /// No description provided for @reminderSaved.
  ///
  /// In en, this message translates to:
  /// **'Reminder saved'**
  String get reminderSaved;

  /// No description provided for @reminderDeleted.
  ///
  /// In en, this message translates to:
  /// **'Reminder deleted'**
  String get reminderDeleted;

  /// No description provided for @reminderMarkedDone.
  ///
  /// In en, this message translates to:
  /// **'Marked as done'**
  String get reminderMarkedDone;

  /// No description provided for @actionMarkDone.
  ///
  /// In en, this message translates to:
  /// **'Mark as done'**
  String get actionMarkDone;

  /// No description provided for @fieldDoneOn.
  ///
  /// In en, this message translates to:
  /// **'Done on'**
  String get fieldDoneOn;

  /// No description provided for @fieldDoneOdometer.
  ///
  /// In en, this message translates to:
  /// **'Odometer then (optional)'**
  String get fieldDoneOdometer;

  /// No description provided for @nextDueTitle.
  ///
  /// In en, this message translates to:
  /// **'Next due'**
  String get nextDueTitle;

  /// No description provided for @nextDueNothing.
  ///
  /// In en, this message translates to:
  /// **'Nothing more due. This reminder was for once only.'**
  String get nextDueNothing;

  /// No description provided for @actionSetDate.
  ///
  /// In en, this message translates to:
  /// **'Set the date'**
  String get actionSetDate;

  /// No description provided for @reminderNeedsDateHint.
  ///
  /// In en, this message translates to:
  /// **'Add the date from your papers'**
  String get reminderNeedsDateHint;

  /// No description provided for @stageDueSoon.
  ///
  /// In en, this message translates to:
  /// **'Due soon'**
  String get stageDueSoon;

  /// No description provided for @stageLater.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get stageLater;

  /// No description provided for @stageNeedsDate.
  ///
  /// In en, this message translates to:
  /// **'Needs a date'**
  String get stageNeedsDate;

  /// No description provided for @stageDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get stageDone;

  /// No description provided for @stageOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get stageOff;

  /// No description provided for @dueOnDate.
  ///
  /// In en, this message translates to:
  /// **'Due {date}'**
  String dueOnDate(String date);

  /// No description provided for @dueAtOdometer.
  ///
  /// In en, this message translates to:
  /// **'At {distance}'**
  String dueAtOdometer(String distance);

  /// No description provided for @everyDistance.
  ///
  /// In en, this message translates to:
  /// **'Every {distance}'**
  String everyDistance(String distance);

  /// No description provided for @doneOnDate.
  ///
  /// In en, this message translates to:
  /// **'Done {date}'**
  String doneOnDate(String date);

  /// No description provided for @errorDueOdometer.
  ///
  /// In en, this message translates to:
  /// **'Enter the odometer it is due at'**
  String get errorDueOdometer;

  /// No description provided for @odometerNow.
  ///
  /// In en, this message translates to:
  /// **'Now: {distance}'**
  String odometerNow(String distance);

  /// No description provided for @notifAskTitle.
  ///
  /// In en, this message translates to:
  /// **'Get reminder alerts?'**
  String get notifAskTitle;

  /// No description provided for @notifAskBody.
  ///
  /// In en, this message translates to:
  /// **'We alert you 7 days and 1 day before insurance, tax and service are due.'**
  String get notifAskBody;

  /// No description provided for @actionAllow.
  ///
  /// In en, this message translates to:
  /// **'Allow'**
  String get actionAllow;

  /// No description provided for @actionNotNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get actionNotNow;

  /// No description provided for @notifOffBanner.
  ///
  /// In en, this message translates to:
  /// **'Alerts are off. Your reminders still show here.'**
  String get notifOffBanner;

  /// No description provided for @actionTurnOn.
  ///
  /// In en, this message translates to:
  /// **'Turn on'**
  String get actionTurnOn;

  /// No description provided for @notifChannelName.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get notifChannelName;

  /// No description provided for @notifChannelDescription.
  ///
  /// In en, this message translates to:
  /// **'Alerts before insurance, tax and service are due'**
  String get notifChannelDescription;

  /// No description provided for @alertDueInDays.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =0{{title} is due today} =1{{title} is due tomorrow} other{{title} is due in {days} days}}'**
  String alertDueInDays(String title, int days);

  /// No description provided for @alertDateBody.
  ///
  /// In en, this message translates to:
  /// **'{vehicle} · due {date}'**
  String alertDateBody(String vehicle, String date);

  /// No description provided for @alertKmTitle.
  ///
  /// In en, this message translates to:
  /// **'{title} is due now'**
  String alertKmTitle(String title);

  /// No description provided for @alertKmBody.
  ///
  /// In en, this message translates to:
  /// **'{vehicle} has reached {distance}.'**
  String alertKmBody(String vehicle, String distance);

  /// No description provided for @devRunReminderCheck.
  ///
  /// In en, this message translates to:
  /// **'Run reminder check now'**
  String get devRunReminderCheck;

  /// No description provided for @devReminderCheckDone.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Check done: no alerts} =1{Check done: 1 alert} other{Check done: {count} alerts}}'**
  String devReminderCheckDone(int count);

  /// No description provided for @devAlertTime.
  ///
  /// In en, this message translates to:
  /// **'Alert time (dev)'**
  String get devAlertTime;

  /// No description provided for @devTestError.
  ///
  /// In en, this message translates to:
  /// **'Make a test error'**
  String get devTestError;

  /// No description provided for @periodLast6Months.
  ///
  /// In en, this message translates to:
  /// **'6 months'**
  String get periodLast6Months;

  /// No description provided for @periodLast12Months.
  ///
  /// In en, this message translates to:
  /// **'12 months'**
  String get periodLast12Months;

  /// No description provided for @periodThisYear.
  ///
  /// In en, this message translates to:
  /// **'This year'**
  String get periodThisYear;

  /// No description provided for @periodLastYear.
  ///
  /// In en, this message translates to:
  /// **'Last year'**
  String get periodLastYear;

  /// No description provided for @reportSpent.
  ///
  /// In en, this message translates to:
  /// **'Spent in this period'**
  String get reportSpent;

  /// No description provided for @reportDriven.
  ///
  /// In en, this message translates to:
  /// **'{distance} driven'**
  String reportDriven(String distance);

  /// No description provided for @reportNothingInPeriod.
  ///
  /// In en, this message translates to:
  /// **'Nothing spent in this period.'**
  String get reportNothingInPeriod;

  /// No description provided for @reportsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No reports yet'**
  String get reportsEmptyTitle;

  /// No description provided for @reportsEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Log a fill-up or an expense and your totals and charts appear here.'**
  String get reportsEmptyBody;

  /// No description provided for @reportWhereTitle.
  ///
  /// In en, this message translates to:
  /// **'Where the money went'**
  String get reportWhereTitle;

  /// No description provided for @sliceFuel.
  ///
  /// In en, this message translates to:
  /// **'Fuel'**
  String get sliceFuel;

  /// No description provided for @sliceMaintenance.
  ///
  /// In en, this message translates to:
  /// **'Maintenance and repairs'**
  String get sliceMaintenance;

  /// No description provided for @sliceInsuranceTax.
  ///
  /// In en, this message translates to:
  /// **'Insurance and tax'**
  String get sliceInsuranceTax;

  /// No description provided for @sliceOther.
  ///
  /// In en, this message translates to:
  /// **'Tolls, fines and other'**
  String get sliceOther;

  /// No description provided for @reportMonthlyTitle.
  ///
  /// In en, this message translates to:
  /// **'Month by month'**
  String get reportMonthlyTitle;

  /// No description provided for @reportYearlyTitle.
  ///
  /// In en, this message translates to:
  /// **'Year by year'**
  String get reportYearlyTitle;

  /// No description provided for @reportNotEnoughData.
  ///
  /// In en, this message translates to:
  /// **'Not enough data yet.'**
  String get reportNotEnoughData;

  /// No description provided for @reportPerDistance.
  ///
  /// In en, this message translates to:
  /// **'{value} per {unit}'**
  String reportPerDistance(String value, String unit);

  /// No description provided for @reportPercent.
  ///
  /// In en, this message translates to:
  /// **'{percent}%'**
  String reportPercent(String percent);

  /// No description provided for @reportPercentUnderOne.
  ///
  /// In en, this message translates to:
  /// **'<1%'**
  String get reportPercentUnderOne;

  /// No description provided for @backupTitle.
  ///
  /// In en, this message translates to:
  /// **'Backup and restore'**
  String get backupTitle;

  /// No description provided for @backupNever.
  ///
  /// In en, this message translates to:
  /// **'No backup yet'**
  String get backupNever;

  /// No description provided for @backupLast.
  ///
  /// In en, this message translates to:
  /// **'Last backup: {date}'**
  String backupLast(String date);

  /// No description provided for @backupWhy.
  ///
  /// In en, this message translates to:
  /// **'Your records are only on this phone. Keep a copy somewhere else, so you can bring them back if you change or lose this phone.'**
  String get backupWhy;

  /// No description provided for @backupContents.
  ///
  /// In en, this message translates to:
  /// **'The file holds your vehicles, number plates, every log with its costs and notes, your reminders and settings. Anyone who has the file can read it.'**
  String get backupContents;

  /// No description provided for @actionShareBackup.
  ///
  /// In en, this message translates to:
  /// **'Share backup'**
  String get actionShareBackup;

  /// No description provided for @actionSaveBackup.
  ///
  /// In en, this message translates to:
  /// **'Save to phone'**
  String get actionSaveBackup;

  /// No description provided for @backupMaking.
  ///
  /// In en, this message translates to:
  /// **'Making the backup…'**
  String get backupMaking;

  /// No description provided for @backupShared.
  ///
  /// In en, this message translates to:
  /// **'Backup shared'**
  String get backupShared;

  /// No description provided for @backupSaved.
  ///
  /// In en, this message translates to:
  /// **'Backup saved'**
  String get backupSaved;

  /// No description provided for @backupFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'The backup was not made'**
  String get backupFailedTitle;

  /// No description provided for @backupUnchanged.
  ///
  /// In en, this message translates to:
  /// **'Your records are safe.'**
  String get backupUnchanged;

  /// No description provided for @restoreHeading.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get restoreHeading;

  /// No description provided for @actionRestoreFile.
  ///
  /// In en, this message translates to:
  /// **'Restore from a file'**
  String get actionRestoreFile;

  /// No description provided for @restoreFileBody.
  ///
  /// In en, this message translates to:
  /// **'Choose a DriveSaathi backup file. You will see what is in it before anything changes.'**
  String get restoreFileBody;

  /// No description provided for @restoreChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking the file…'**
  String get restoreChecking;

  /// No description provided for @restoreAskTitle.
  ///
  /// In en, this message translates to:
  /// **'Restore this backup?'**
  String get restoreAskTitle;

  /// No description provided for @restoreMadeOn.
  ///
  /// In en, this message translates to:
  /// **'Made on'**
  String get restoreMadeOn;

  /// No description provided for @restoreLogs.
  ///
  /// In en, this message translates to:
  /// **'Logs'**
  String get restoreLogs;

  /// No description provided for @restoreReplaces.
  ///
  /// In en, this message translates to:
  /// **'This replaces everything now on this phone: {vehicles} and {logs}. Nothing is merged.'**
  String restoreReplaces(String vehicles, String logs);

  /// No description provided for @countVehicles.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 vehicle} other{{count} vehicles}}'**
  String countVehicles(int count);

  /// No description provided for @countLogs.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 log} other{{count} logs}}'**
  String countLogs(int count);

  /// No description provided for @restoreCanUndo.
  ///
  /// In en, this message translates to:
  /// **'A safety copy is kept for 7 days, so you can undo this.'**
  String get restoreCanUndo;

  /// No description provided for @restoreNothingHere.
  ///
  /// In en, this message translates to:
  /// **'There are no records on this phone yet, so nothing will be lost.'**
  String get restoreNothingHere;

  /// No description provided for @actionRestore.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get actionRestore;

  /// No description provided for @restoreWorking.
  ///
  /// In en, this message translates to:
  /// **'Restoring…'**
  String get restoreWorking;

  /// No description provided for @restoreDone.
  ///
  /// In en, this message translates to:
  /// **'Backup restored'**
  String get restoreDone;

  /// No description provided for @restoreFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'This file can\'t be restored'**
  String get restoreFailedTitle;

  /// No description provided for @restoreUnchanged.
  ///
  /// In en, this message translates to:
  /// **'Nothing on your phone was changed.'**
  String get restoreUnchanged;

  /// No description provided for @actionUndoRestore.
  ///
  /// In en, this message translates to:
  /// **'Undo restore'**
  String get actionUndoRestore;

  /// No description provided for @undoRestoreBody.
  ///
  /// In en, this message translates to:
  /// **'Restored on {date}. You can bring back what was here before until {until}.'**
  String undoRestoreBody(String date, String until);

  /// No description provided for @undoRestoreAskTitle.
  ///
  /// In en, this message translates to:
  /// **'Undo the restore?'**
  String get undoRestoreAskTitle;

  /// No description provided for @undoRestoreAskBody.
  ///
  /// In en, this message translates to:
  /// **'Your earlier records come back. Anything you added since the restore is lost.'**
  String get undoRestoreAskBody;

  /// No description provided for @undoRestoreDone.
  ///
  /// In en, this message translates to:
  /// **'Your earlier records are back'**
  String get undoRestoreDone;

  /// No description provided for @undoRestoreFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'The restore could not be undone'**
  String get undoRestoreFailedTitle;

  /// No description provided for @problemUnreadable.
  ///
  /// In en, this message translates to:
  /// **'The file could not be opened. Save it to your phone first, then choose it again.'**
  String get problemUnreadable;

  /// No description provided for @problemNotZip.
  ///
  /// In en, this message translates to:
  /// **'This is not a DriveSaathi backup. Choose a file with a name like {name}.'**
  String problemNotZip(String name);

  /// No description provided for @problemNotBackup.
  ///
  /// In en, this message translates to:
  /// **'This zip file was not made by DriveSaathi. Choose a file with a name like {name}.'**
  String problemNotBackup(String name);

  /// No description provided for @problemCutOff.
  ///
  /// In en, this message translates to:
  /// **'Part of the file is missing. Download or copy it again.'**
  String get problemCutOff;

  /// No description provided for @problemNewerVersion.
  ///
  /// In en, this message translates to:
  /// **'This backup was made by a newer version of DriveSaathi. Update the app first.'**
  String get problemNewerVersion;

  /// No description provided for @problemTooLarge.
  ///
  /// In en, this message translates to:
  /// **'The file is too large to be a DriveSaathi backup.'**
  String get problemTooLarge;

  /// No description provided for @problemUnexpectedFiles.
  ///
  /// In en, this message translates to:
  /// **'The file holds things a backup never has, so it was not opened.'**
  String get problemUnexpectedFiles;

  /// No description provided for @problemChecksum.
  ///
  /// In en, this message translates to:
  /// **'The file was changed or damaged after it was made. Use another copy of the backup.'**
  String get problemChecksum;

  /// No description provided for @problemDamagedRecords.
  ///
  /// In en, this message translates to:
  /// **'The records in this file are damaged. Use an older backup.'**
  String get problemDamagedRecords;

  /// No description provided for @problemNoSpace.
  ///
  /// In en, this message translates to:
  /// **'Your phone\'s storage is full. Free some space and try again.'**
  String get problemNoSpace;

  /// No description provided for @problemFailed.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get problemFailed;

  /// No description provided for @actionChooseAnother.
  ///
  /// In en, this message translates to:
  /// **'Choose another file'**
  String get actionChooseAnother;

  /// No description provided for @feedbackTitle.
  ///
  /// In en, this message translates to:
  /// **'Send feedback'**
  String get feedbackTitle;

  /// No description provided for @feedbackBody.
  ///
  /// In en, this message translates to:
  /// **'Tell us what to add or fix.'**
  String get feedbackBody;

  /// No description provided for @feedbackIdea.
  ///
  /// In en, this message translates to:
  /// **'Idea'**
  String get feedbackIdea;

  /// No description provided for @feedbackProblem.
  ///
  /// In en, this message translates to:
  /// **'Problem'**
  String get feedbackProblem;

  /// No description provided for @feedbackPartner.
  ///
  /// In en, this message translates to:
  /// **'Partner with us'**
  String get feedbackPartner;

  /// No description provided for @fieldFeedbackMessage.
  ///
  /// In en, this message translates to:
  /// **'Your message'**
  String get fieldFeedbackMessage;

  /// No description provided for @fieldFeedbackContact.
  ///
  /// In en, this message translates to:
  /// **'Phone or email, for a reply (optional)'**
  String get fieldFeedbackContact;

  /// No description provided for @feedbackLength.
  ///
  /// In en, this message translates to:
  /// **'{used} of {max}'**
  String feedbackLength(String used, String max);

  /// No description provided for @feedbackWhatIsSent.
  ///
  /// In en, this message translates to:
  /// **'Only what you write here is sent, with the app version, the language and the time. Your vehicles and logs are never sent.'**
  String get feedbackWhatIsSent;

  /// No description provided for @feedbackTestNote.
  ///
  /// In en, this message translates to:
  /// **'Test version: this stays on your phone and is not sent to anyone.'**
  String get feedbackTestNote;

  /// No description provided for @actionSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get actionSend;

  /// No description provided for @feedbackSent.
  ///
  /// In en, this message translates to:
  /// **'Thank you for your feedback'**
  String get feedbackSent;

  /// No description provided for @feedbackMessageRequired.
  ///
  /// In en, this message translates to:
  /// **'Write your message first'**
  String get feedbackMessageRequired;

  /// No description provided for @feedbackFailed.
  ///
  /// In en, this message translates to:
  /// **'It was not sent. Your message is still here, please try again.'**
  String get feedbackFailed;

  /// No description provided for @feedbackNoInternet.
  ///
  /// In en, this message translates to:
  /// **'There was no connection, so it was not sent. Your message is still here.'**
  String get feedbackNoInternet;

  /// No description provided for @feedbackTooSlow.
  ///
  /// In en, this message translates to:
  /// **'This took too long, so it was stopped. Your message is still here. You can send it again; it will not arrive twice.'**
  String get feedbackTooSlow;

  /// No description provided for @feedbackMaybeSent.
  ///
  /// In en, this message translates to:
  /// **'This message may have reached us already. We could not check, so it is still here.'**
  String get feedbackMaybeSent;

  /// No description provided for @countryPk.
  ///
  /// In en, this message translates to:
  /// **'Pakistan'**
  String get countryPk;

  /// No description provided for @countryAe.
  ///
  /// In en, this message translates to:
  /// **'United Arab Emirates'**
  String get countryAe;

  /// No description provided for @countrySa.
  ///
  /// In en, this message translates to:
  /// **'Saudi Arabia'**
  String get countrySa;

  /// No description provided for @countryQa.
  ///
  /// In en, this message translates to:
  /// **'Qatar'**
  String get countryQa;

  /// No description provided for @countryKw.
  ///
  /// In en, this message translates to:
  /// **'Kuwait'**
  String get countryKw;

  /// No description provided for @countryOm.
  ///
  /// In en, this message translates to:
  /// **'Oman'**
  String get countryOm;

  /// No description provided for @countryBh.
  ///
  /// In en, this message translates to:
  /// **'Bahrain'**
  String get countryBh;

  /// No description provided for @countryGb.
  ///
  /// In en, this message translates to:
  /// **'United Kingdom'**
  String get countryGb;

  /// No description provided for @countryUs.
  ///
  /// In en, this message translates to:
  /// **'United States'**
  String get countryUs;

  /// No description provided for @countryCa.
  ///
  /// In en, this message translates to:
  /// **'Canada'**
  String get countryCa;

  /// No description provided for @countryAu.
  ///
  /// In en, this message translates to:
  /// **'Australia'**
  String get countryAu;

  /// No description provided for @countryDe.
  ///
  /// In en, this message translates to:
  /// **'Germany'**
  String get countryDe;

  /// No description provided for @countryFr.
  ///
  /// In en, this message translates to:
  /// **'France'**
  String get countryFr;

  /// No description provided for @countryIt.
  ///
  /// In en, this message translates to:
  /// **'Italy'**
  String get countryIt;

  /// No description provided for @countryEs.
  ///
  /// In en, this message translates to:
  /// **'Spain'**
  String get countryEs;

  /// No description provided for @countryNl.
  ///
  /// In en, this message translates to:
  /// **'Netherlands'**
  String get countryNl;

  /// No description provided for @countryIe.
  ///
  /// In en, this message translates to:
  /// **'Ireland'**
  String get countryIe;

  /// No description provided for @keypadDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete last digit'**
  String get keypadDelete;

  /// No description provided for @backupAgain.
  ///
  /// In en, this message translates to:
  /// **'Make a new backup now and then, so newer logs are safe too.'**
  String get backupAgain;

  /// No description provided for @holdFileTitle.
  ///
  /// In en, this message translates to:
  /// **'Press and hold the file'**
  String get holdFileTitle;

  /// No description provided for @holdFileBody.
  ///
  /// In en, this message translates to:
  /// **'On this phone, a short tap only looks inside the file. Press and hold your backup until it is selected, then tap Open at the top.'**
  String get holdFileBody;

  /// No description provided for @aboutTitle.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get aboutTitle;

  /// No description provided for @aboutVersion.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String aboutVersion(String version);

  /// No description provided for @aboutPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Your records stay on your phone, and in your own Google Drive if you turn that on. We get only the feedback you write, and crash reports and usage counts if they are on. Ads in the free version come from Google.'**
  String get aboutPrivacy;

  /// No description provided for @aboutPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get aboutPolicy;

  /// No description provided for @aboutPolicyBody.
  ///
  /// In en, this message translates to:
  /// **'Opens in your browser'**
  String get aboutPolicyBody;

  /// No description provided for @aboutSupport.
  ///
  /// In en, this message translates to:
  /// **'Email us'**
  String get aboutSupport;

  /// No description provided for @aboutLicences.
  ///
  /// In en, this message translates to:
  /// **'Font and open-source licences'**
  String get aboutLicences;

  /// No description provided for @aboutLinkCopied.
  ///
  /// In en, this message translates to:
  /// **'No app could open this, so the address was copied.'**
  String get aboutLinkCopied;

  /// No description provided for @adLabel.
  ///
  /// In en, this message translates to:
  /// **'Ad'**
  String get adLabel;

  /// No description provided for @vehicleLimitOffer.
  ///
  /// In en, this message translates to:
  /// **'Watch a short ad to add one more. With Pro there is no limit and there are no ads. The vehicles you have stay as they are.'**
  String get vehicleLimitOffer;

  /// No description provided for @actionWatchAd.
  ///
  /// In en, this message translates to:
  /// **'Watch an ad'**
  String get actionWatchAd;

  /// No description provided for @adLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading the ad…'**
  String get adLoading;

  /// No description provided for @adClosedEarly.
  ///
  /// In en, this message translates to:
  /// **'The ad was closed before the end, so no vehicle was unlocked.'**
  String get adClosedEarly;

  /// No description provided for @adNotAvailable.
  ///
  /// In en, this message translates to:
  /// **'There is no ad right now, so you can add this vehicle without one.'**
  String get adNotAvailable;

  /// No description provided for @proTitle.
  ///
  /// In en, this message translates to:
  /// **'DriveSaathi Pro'**
  String get proTitle;

  /// No description provided for @proTagline.
  ///
  /// In en, this message translates to:
  /// **'Pay once. No ads, no monthly fee.'**
  String get proTagline;

  /// No description provided for @proNoAds.
  ///
  /// In en, this message translates to:
  /// **'No ads anywhere in the app'**
  String get proNoAds;

  /// No description provided for @proVehicles.
  ///
  /// In en, this message translates to:
  /// **'As many vehicles as you like'**
  String get proVehicles;

  /// No description provided for @proSupport.
  ///
  /// In en, this message translates to:
  /// **'Helps us keep DriveSaathi going'**
  String get proSupport;

  /// No description provided for @proStaysFree.
  ///
  /// In en, this message translates to:
  /// **'Logs, reports, reminders and backups stay free for everyone.'**
  String get proStaysFree;

  /// No description provided for @proPayment.
  ///
  /// In en, this message translates to:
  /// **'You pay through Google Play. We never see your card.'**
  String get proPayment;

  /// No description provided for @actionBuyPro.
  ///
  /// In en, this message translates to:
  /// **'Get Pro for {price}'**
  String actionBuyPro(String price);

  /// No description provided for @actionGetPro.
  ///
  /// In en, this message translates to:
  /// **'Get Pro'**
  String get actionGetPro;

  /// No description provided for @actionRestorePurchase.
  ///
  /// In en, this message translates to:
  /// **'Restore purchase'**
  String get actionRestorePurchase;

  /// No description provided for @proOwnedTitle.
  ///
  /// In en, this message translates to:
  /// **'You have Pro'**
  String get proOwnedTitle;

  /// No description provided for @proOwnedBody.
  ///
  /// In en, this message translates to:
  /// **'Thank you! There are no ads and no vehicle limit.'**
  String get proOwnedBody;

  /// No description provided for @proPending.
  ///
  /// In en, this message translates to:
  /// **'Your payment is not finished yet. Pro starts by itself as soon as Google Play has received it.'**
  String get proPending;

  /// No description provided for @proUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Google Play did not answer, so there is no price right now. Check your internet and try again.'**
  String get proUnavailable;

  /// No description provided for @proFailed.
  ///
  /// In en, this message translates to:
  /// **'The purchase did not go through. Please try again.'**
  String get proFailed;

  /// No description provided for @proNotFound.
  ///
  /// In en, this message translates to:
  /// **'No Pro purchase was found for this Google account.'**
  String get proNotFound;

  /// No description provided for @proCheckFailed.
  ///
  /// In en, this message translates to:
  /// **'Google Play did not answer. Please try again later.'**
  String get proCheckFailed;

  /// No description provided for @proTestNote.
  ///
  /// In en, this message translates to:
  /// **'Test version: nothing is really bought or paid.'**
  String get proTestNote;

  /// No description provided for @actionTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get actionTryAgain;

  /// No description provided for @settingsStatistics.
  ///
  /// In en, this message translates to:
  /// **'Share usage counts'**
  String get settingsStatistics;

  /// No description provided for @settingsStatisticsBody.
  ///
  /// In en, this message translates to:
  /// **'Counts steps such as a first log or a backup, so we know what helps. Never your vehicles, plates, amounts or notes.'**
  String get settingsStatisticsBody;

  /// No description provided for @settingsAdChoices.
  ///
  /// In en, this message translates to:
  /// **'Ad choices'**
  String get settingsAdChoices;

  /// No description provided for @settingsAdChoicesBody.
  ///
  /// In en, this message translates to:
  /// **'Change what you agreed to about ads.'**
  String get settingsAdChoicesBody;

  /// No description provided for @followCountryTitle.
  ///
  /// In en, this message translates to:
  /// **'Change currency and units too?'**
  String get followCountryTitle;

  /// No description provided for @followCountryBody.
  ///
  /// In en, this message translates to:
  /// **'Usual in {country}: {units}.'**
  String followCountryBody(String country, String units);

  /// No description provided for @actionKeepMine.
  ///
  /// In en, this message translates to:
  /// **'Keep mine'**
  String get actionKeepMine;

  /// No description provided for @changeCurrencyTitle.
  ///
  /// In en, this message translates to:
  /// **'Change currency to {currency}?'**
  String changeCurrencyTitle(String currency);

  /// No description provided for @changeCurrencyBody.
  ///
  /// In en, this message translates to:
  /// **'Costs you logged before keep their own currency. Totals and reports count only costs in {currency}.'**
  String changeCurrencyBody(String currency);

  /// No description provided for @statTotalCost.
  ///
  /// In en, this message translates to:
  /// **'Total cost'**
  String get statTotalCost;

  /// No description provided for @statAverageMileage.
  ///
  /// In en, this message translates to:
  /// **'Avg mileage'**
  String get statAverageMileage;

  /// No description provided for @fuelPriceSince.
  ///
  /// In en, this message translates to:
  /// **'since {date}'**
  String fuelPriceSince(String date);

  /// No description provided for @firstEstimate.
  ///
  /// In en, this message translates to:
  /// **'Rough estimate: about {amount} of fuel a month'**
  String firstEstimate(String amount);

  /// No description provided for @firstEstimateBasis.
  ///
  /// In en, this message translates to:
  /// **'For {distance} a month at {mileage}. Your own numbers replace this once you log fuel.'**
  String firstEstimateBasis(String distance, String mileage);

  /// No description provided for @batteryTipTitle.
  ///
  /// In en, this message translates to:
  /// **'Make sure alerts arrive on time'**
  String get batteryTipTitle;

  /// No description provided for @batteryTipBody.
  ///
  /// In en, this message translates to:
  /// **'Phones like yours stop apps to save battery, and then alerts come late. In the app settings, open Battery and let DriveSaathi run in the background.'**
  String get batteryTipBody;

  /// No description provided for @actionOpenSettings.
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get actionOpenSettings;

  /// No description provided for @driveTitle.
  ///
  /// In en, this message translates to:
  /// **'Automatic backup'**
  String get driveTitle;

  /// No description provided for @driveOffBody.
  ///
  /// In en, this message translates to:
  /// **'Once a week, DriveSaathi can save a copy in your own Google Drive. The copy sits in a hidden folder that only this app opens. We cannot see it.'**
  String get driveOffBody;

  /// No description provided for @actionDriveOn.
  ///
  /// In en, this message translates to:
  /// **'Back up to Google Drive'**
  String get actionDriveOn;

  /// No description provided for @driveOn.
  ///
  /// In en, this message translates to:
  /// **'On: a new copy every week, and sooner after many changes.'**
  String get driveOn;

  /// No description provided for @driveAccount.
  ///
  /// In en, this message translates to:
  /// **'Google account: {account}'**
  String driveAccount(String account);

  /// No description provided for @driveLast.
  ///
  /// In en, this message translates to:
  /// **'Last copy in Google Drive: {date}'**
  String driveLast(String date);

  /// No description provided for @driveNever.
  ///
  /// In en, this message translates to:
  /// **'No copy in Google Drive yet'**
  String get driveNever;

  /// No description provided for @actionDriveNow.
  ///
  /// In en, this message translates to:
  /// **'Back up now'**
  String get actionDriveNow;

  /// No description provided for @actionTurnOff.
  ///
  /// In en, this message translates to:
  /// **'Turn off'**
  String get actionTurnOff;

  /// No description provided for @driveOffAskTitle.
  ///
  /// In en, this message translates to:
  /// **'Turn off automatic backup?'**
  String get driveOffAskTitle;

  /// No description provided for @driveOffAskBody.
  ///
  /// In en, this message translates to:
  /// **'The copies in Google Drive can stay, or be deleted for good. The records on this phone do not change.'**
  String get driveOffAskBody;

  /// No description provided for @actionDriveOffKeep.
  ///
  /// In en, this message translates to:
  /// **'Turn off, keep the copies'**
  String get actionDriveOffKeep;

  /// No description provided for @actionDriveOffDelete.
  ///
  /// In en, this message translates to:
  /// **'Turn off and delete the copies'**
  String get actionDriveOffDelete;

  /// No description provided for @driveSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved in your Google Drive'**
  String get driveSaved;

  /// No description provided for @driveTurnedOff.
  ///
  /// In en, this message translates to:
  /// **'Automatic backup is off'**
  String get driveTurnedOff;

  /// No description provided for @driveCopiesDeleted.
  ///
  /// In en, this message translates to:
  /// **'Automatic backup is off and the copies are deleted'**
  String get driveCopiesDeleted;

  /// No description provided for @driveNeedsPermission.
  ///
  /// In en, this message translates to:
  /// **'Google Drive needs your permission again. Until then no new copies are made.'**
  String get driveNeedsPermission;

  /// No description provided for @driveWorking.
  ///
  /// In en, this message translates to:
  /// **'Working with Google Drive…'**
  String get driveWorking;

  /// No description provided for @problemDriveInternet.
  ///
  /// In en, this message translates to:
  /// **'Google Drive could not be reached. Check your internet and try again.'**
  String get problemDriveInternet;

  /// No description provided for @problemDrivePermission.
  ///
  /// In en, this message translates to:
  /// **'DriveSaathi does not have your permission for Google Drive.'**
  String get problemDrivePermission;

  /// No description provided for @problemDriveFull.
  ///
  /// In en, this message translates to:
  /// **'Your Google storage is full. Free some space there and try again.'**
  String get problemDriveFull;

  /// No description provided for @problemDriveFailed.
  ///
  /// In en, this message translates to:
  /// **'Google Drive did not do what we asked. Please try again later.'**
  String get problemDriveFailed;

  /// No description provided for @driveFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'This did not work with Google Drive'**
  String get driveFailedTitle;

  /// No description provided for @restoreDriveBody.
  ///
  /// In en, this message translates to:
  /// **'If you backed up to Google Drive before, choose one of those copies.'**
  String get restoreDriveBody;

  /// No description provided for @actionRestoreDrive.
  ///
  /// In en, this message translates to:
  /// **'Restore from Google Drive'**
  String get actionRestoreDrive;

  /// No description provided for @driveCopiesTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose a copy'**
  String get driveCopiesTitle;

  /// No description provided for @driveNoCopiesTitle.
  ///
  /// In en, this message translates to:
  /// **'No copy found'**
  String get driveNoCopiesTitle;

  /// No description provided for @driveNoCopies.
  ///
  /// In en, this message translates to:
  /// **'This Google account has no DriveSaathi copy. Perhaps you used another account.'**
  String get driveNoCopies;

  /// No description provided for @restoreDoneDrive.
  ///
  /// In en, this message translates to:
  /// **'Your records are back. Automatic backup to Google Drive is on.'**
  String get restoreDoneDrive;

  /// No description provided for @driveTestNote.
  ///
  /// In en, this message translates to:
  /// **'Test version: these copies stay on this phone and do not go to Google Drive.'**
  String get driveTestNote;

  /// No description provided for @devRemovePro.
  ///
  /// In en, this message translates to:
  /// **'Remove test Pro'**
  String get devRemovePro;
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
