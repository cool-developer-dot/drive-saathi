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
  String get settingsCrashReports => 'Send crash reports';

  @override
  String get settingsCrashReportsBody =>
      'Shows us where the app failed. Never your vehicles, plates, amounts or notes.';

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

  @override
  String get actionEdit => 'Edit';

  @override
  String get actionDelete => 'Delete';

  @override
  String get actionCancel => 'Cancel';

  @override
  String get actionUndo => 'Undo';

  @override
  String get actionAddVehicle => 'Add vehicle';

  @override
  String get actionUseVehicle => 'Use this vehicle';

  @override
  String get actionManageVehicles => 'Manage vehicles';

  @override
  String get actionClearFilters => 'Clear filters';

  @override
  String get actionFixReading => 'Fix reading';

  @override
  String get actionMeterReplaced => 'Meter replaced';

  @override
  String get changesSaved => 'Changes saved';

  @override
  String get vehiclesEmptyTitle => 'No vehicles yet';

  @override
  String get vehiclesEmptyBody =>
      'Add your car or bike to start logging fuel and costs.';

  @override
  String get addVehicleTitle => 'Add vehicle';

  @override
  String get editVehicleTitle => 'Edit vehicle';

  @override
  String get vehicleInUse => 'In use';

  @override
  String get vehicleSaved => 'Vehicle saved';

  @override
  String get vehicleDeleted => 'Vehicle deleted';

  @override
  String deleteVehicleTitle(String name) {
    return 'Delete $name?';
  }

  @override
  String get deleteVehicleBody =>
      'Its fuel, expense and service logs are hidden too. You can undo this for a few seconds.';

  @override
  String get vehicleLimitTitle => 'Vehicle limit reached';

  @override
  String vehicleLimitBody(int count) {
    return 'The free plan includes up to $count vehicles.';
  }

  @override
  String get switchVehicleTitle => 'Switch vehicle';

  @override
  String get editFuelTitle => 'Edit fill-up';

  @override
  String get missedFillTitle => 'Missed a fill-up before this';

  @override
  String get missedFillBody => 'Mileage starts again from the next full tank.';

  @override
  String get estimatedLabel => 'Estimated';

  @override
  String get fieldDate => 'Date';

  @override
  String get dateToday => 'Today';

  @override
  String get meterLowerTitle => 'Lower than the last reading';

  @override
  String meterLowerBody(String previous) {
    return 'The last reading was $previous. If the meter was replaced, a new count starts here and mileage won\'t span the change.';
  }

  @override
  String get meterReplacedTag => 'New meter';

  @override
  String get addExpenseTitle => 'Add expense';

  @override
  String get editExpenseTitle => 'Edit expense';

  @override
  String get fieldCategory => 'Category';

  @override
  String get fieldAmount => 'Amount';

  @override
  String get fieldNote => 'Note (optional)';

  @override
  String get expenseSaved => 'Expense saved';

  @override
  String get categoryRoadTax => 'Road tax';

  @override
  String get categoryTrafficFine => 'Traffic fine';

  @override
  String get categoryTollPlain => 'Toll';

  @override
  String get addServiceTitle => 'Add service';

  @override
  String get editServiceTitle => 'Edit service';

  @override
  String get fieldServiceKind => 'What was done';

  @override
  String get serviceOilChange => 'Oil change';

  @override
  String get serviceGeneral => 'General service';

  @override
  String get serviceTyres => 'Tyres';

  @override
  String get serviceBattery => 'Battery';

  @override
  String get serviceBrakes => 'Brakes';

  @override
  String get serviceOther => 'Other';

  @override
  String get fieldCostOptional => 'Cost (optional)';

  @override
  String get serviceSaved => 'Service saved';

  @override
  String get addOdometerTitle => 'Odometer reading';

  @override
  String get editOdometerTitle => 'Edit reading';

  @override
  String get odometerSaved => 'Reading saved';

  @override
  String get odometerRequired => 'Enter the reading';

  @override
  String get historyEmptyTitle => 'Nothing logged yet';

  @override
  String get historyEmptyBody =>
      'Fill-ups, expenses and services you log show up here.';

  @override
  String get historyNoMatchTitle => 'No matching logs';

  @override
  String get historyNoMatchBody => 'Try another type or vehicle.';

  @override
  String get filterAll => 'All';

  @override
  String get filterExpenses => 'Expenses';

  @override
  String get allVehicles => 'All vehicles';

  @override
  String get logDeleted => 'Entry deleted';

  @override
  String get partialFill => 'Partial';

  @override
  String get fieldStartingOdometer => 'Odometer when added';

  @override
  String get dashboardMileageNeedsFull =>
      'Fill the tank to full to start tracking mileage.';

  @override
  String get dashboardMileageAfterNextFull =>
      'Mileage appears after your next full tank.';

  @override
  String excludedRecords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count records in other currencies are not counted',
      one: '1 record in another currency is not counted',
    );
    return '$_temp0';
  }

  @override
  String get valueUnknown => '—';

  @override
  String get reminderCustom => 'Reminder';

  @override
  String get remindersEmptyTitle => 'No reminders yet';

  @override
  String get remindersEmptyBody =>
      'Add oil changes, insurance and tax dates. DriveSaathi will remind you in time.';

  @override
  String get actionAddReminder => 'Add reminder';

  @override
  String get addReminderTitle => 'New reminder';

  @override
  String get editReminderTitle => 'Edit reminder';

  @override
  String get fieldReminderKind => 'Remind me about';

  @override
  String get fieldReminderName => 'Name';

  @override
  String get fieldReminderNameHint => 'For example, car wash';

  @override
  String get fieldTrackBy => 'Remind me by';

  @override
  String get trackByDate => 'Date';

  @override
  String get trackByDistance => 'Distance';

  @override
  String get trackByBoth => 'Both';

  @override
  String get fieldDueDate => 'Due date';

  @override
  String get fieldDueOdometer => 'Due at odometer';

  @override
  String get fieldRepeats => 'Repeats';

  @override
  String get repeatOnce => 'Once';

  @override
  String repeatEveryMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Every $count months',
      one: 'Every month',
    );
    return '$_temp0';
  }

  @override
  String get repeatEveryYear => 'Every year';

  @override
  String repeatEveryDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Every $count days',
      one: 'Every day',
    );
    return '$_temp0';
  }

  @override
  String get fieldRepeatDistance => 'Repeat every (optional)';

  @override
  String get fieldReminderOn => 'Alerts on';

  @override
  String get reminderSaved => 'Reminder saved';

  @override
  String get reminderDeleted => 'Reminder deleted';

  @override
  String get reminderMarkedDone => 'Marked as done';

  @override
  String get actionMarkDone => 'Mark as done';

  @override
  String get fieldDoneOn => 'Done on';

  @override
  String get fieldDoneOdometer => 'Odometer then (optional)';

  @override
  String get nextDueTitle => 'Next due';

  @override
  String get nextDueNothing =>
      'Nothing more due. This reminder was for once only.';

  @override
  String get actionSetDate => 'Set the date';

  @override
  String get reminderNeedsDateHint => 'Add the date from your papers';

  @override
  String get stageDueSoon => 'Due soon';

  @override
  String get stageLater => 'Later';

  @override
  String get stageNeedsDate => 'Needs a date';

  @override
  String get stageDone => 'Done';

  @override
  String get stageOff => 'Off';

  @override
  String dueOnDate(String date) {
    return 'Due $date';
  }

  @override
  String dueAtOdometer(String distance) {
    return 'At $distance';
  }

  @override
  String everyDistance(String distance) {
    return 'Every $distance';
  }

  @override
  String doneOnDate(String date) {
    return 'Done $date';
  }

  @override
  String get errorDueOdometer => 'Enter the odometer it is due at';

  @override
  String odometerNow(String distance) {
    return 'Now: $distance';
  }

  @override
  String get notifAskTitle => 'Get reminder alerts?';

  @override
  String get notifAskBody =>
      'We alert you 7 days and 1 day before insurance, tax and service are due.';

  @override
  String get actionAllow => 'Allow';

  @override
  String get actionNotNow => 'Not now';

  @override
  String get notifOffBanner =>
      'Alerts are off. Your reminders still show here.';

  @override
  String get actionTurnOn => 'Turn on';

  @override
  String get notifChannelName => 'Reminders';

  @override
  String get notifChannelDescription =>
      'Alerts before insurance, tax and service are due';

  @override
  String alertDueInDays(String title, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$title is due in $days days',
      one: '$title is due tomorrow',
      zero: '$title is due today',
    );
    return '$_temp0';
  }

  @override
  String alertDateBody(String vehicle, String date) {
    return '$vehicle · due $date';
  }

  @override
  String alertKmTitle(String title) {
    return '$title is due now';
  }

  @override
  String alertKmBody(String vehicle, String distance) {
    return '$vehicle has reached $distance.';
  }

  @override
  String get devRunReminderCheck => 'Run reminder check now';

  @override
  String devReminderCheckDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Check done: $count alerts',
      one: 'Check done: 1 alert',
      zero: 'Check done: no alerts',
    );
    return '$_temp0';
  }

  @override
  String get devAlertTime => 'Alert time (dev)';

  @override
  String get devTestError => 'Make a test error';

  @override
  String get periodLast6Months => '6 months';

  @override
  String get periodLast12Months => '12 months';

  @override
  String get periodThisYear => 'This year';

  @override
  String get periodLastYear => 'Last year';

  @override
  String get reportSpent => 'Spent in this period';

  @override
  String reportDriven(String distance) {
    return '$distance driven';
  }

  @override
  String get reportNothingInPeriod => 'Nothing spent in this period.';

  @override
  String get reportsEmptyTitle => 'No reports yet';

  @override
  String get reportsEmptyBody =>
      'Log a fill-up or an expense and your totals and charts appear here.';

  @override
  String get reportWhereTitle => 'Where the money went';

  @override
  String get sliceFuel => 'Fuel';

  @override
  String get sliceMaintenance => 'Maintenance and repairs';

  @override
  String get sliceInsuranceTax => 'Insurance and tax';

  @override
  String get sliceOther => 'Tolls, fines and other';

  @override
  String get reportMonthlyTitle => 'Month by month';

  @override
  String get reportYearlyTitle => 'Year by year';

  @override
  String get reportNotEnoughData => 'Not enough data yet.';

  @override
  String reportPerDistance(String value, String unit) {
    return '$value per $unit';
  }

  @override
  String reportPercent(String percent) {
    return '$percent%';
  }

  @override
  String get reportPercentUnderOne => '<1%';

  @override
  String get backupTitle => 'Backup and restore';

  @override
  String get backupNever => 'No backup yet';

  @override
  String backupLast(String date) {
    return 'Last backup: $date';
  }

  @override
  String get backupWhy =>
      'Your records are only on this phone. Keep a copy somewhere else, so you can bring them back if you change or lose this phone.';

  @override
  String get backupContents =>
      'The file holds your vehicles, number plates, every log with its costs and notes, your reminders and settings. Anyone who has the file can read it.';

  @override
  String get actionShareBackup => 'Share backup';

  @override
  String get actionSaveBackup => 'Save to phone';

  @override
  String get backupMaking => 'Making the backup…';

  @override
  String get backupShared => 'Backup shared';

  @override
  String get backupSaved => 'Backup saved';

  @override
  String get backupFailedTitle => 'The backup was not made';

  @override
  String get backupUnchanged => 'Your records are safe.';

  @override
  String get restoreHeading => 'Restore';

  @override
  String get actionRestoreFile => 'Restore from a file';

  @override
  String get restoreFileBody =>
      'Choose a DriveSaathi backup file. You will see what is in it before anything changes.';

  @override
  String get restoreChecking => 'Checking the file…';

  @override
  String get restoreAskTitle => 'Restore this backup?';

  @override
  String get restoreMadeOn => 'Made on';

  @override
  String get restoreLogs => 'Logs';

  @override
  String restoreReplaces(String vehicles, String logs) {
    return 'This replaces everything now on this phone: $vehicles and $logs. Nothing is merged.';
  }

  @override
  String countVehicles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count vehicles',
      one: '1 vehicle',
    );
    return '$_temp0';
  }

  @override
  String countLogs(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count logs',
      one: '1 log',
    );
    return '$_temp0';
  }

  @override
  String get restoreCanUndo =>
      'A safety copy is kept for 7 days, so you can undo this.';

  @override
  String get restoreNothingHere =>
      'There are no records on this phone yet, so nothing will be lost.';

  @override
  String get actionRestore => 'Restore';

  @override
  String get restoreWorking => 'Restoring…';

  @override
  String get restoreDone => 'Backup restored';

  @override
  String get restoreFailedTitle => 'This file can\'t be restored';

  @override
  String get restoreUnchanged => 'Nothing on your phone was changed.';

  @override
  String get actionUndoRestore => 'Undo restore';

  @override
  String undoRestoreBody(String date, String until) {
    return 'Restored on $date. You can bring back what was here before until $until.';
  }

  @override
  String get undoRestoreAskTitle => 'Undo the restore?';

  @override
  String get undoRestoreAskBody =>
      'Your earlier records come back. Anything you added since the restore is lost.';

  @override
  String get undoRestoreDone => 'Your earlier records are back';

  @override
  String get undoRestoreFailedTitle => 'The restore could not be undone';

  @override
  String get problemUnreadable =>
      'The file could not be opened. Save it to your phone first, then choose it again.';

  @override
  String problemNotZip(String name) {
    return 'This is not a DriveSaathi backup. Choose a file with a name like $name.';
  }

  @override
  String problemNotBackup(String name) {
    return 'This zip file was not made by DriveSaathi. Choose a file with a name like $name.';
  }

  @override
  String get problemCutOff =>
      'Part of the file is missing. Download or copy it again.';

  @override
  String get problemNewerVersion =>
      'This backup was made by a newer version of DriveSaathi. Update the app first.';

  @override
  String get problemTooLarge =>
      'The file is too large to be a DriveSaathi backup.';

  @override
  String get problemUnexpectedFiles =>
      'The file holds things a backup never has, so it was not opened.';

  @override
  String get problemChecksum =>
      'The file was changed or damaged after it was made. Use another copy of the backup.';

  @override
  String get problemDamagedRecords =>
      'The records in this file are damaged. Use an older backup.';

  @override
  String get problemNoSpace =>
      'Your phone\'s storage is full. Free some space and try again.';

  @override
  String get problemFailed => 'Something went wrong. Please try again.';

  @override
  String get actionChooseAnother => 'Choose another file';

  @override
  String get feedbackTitle => 'Send feedback';

  @override
  String get feedbackBody => 'Tell us what to add or fix.';

  @override
  String get feedbackIdea => 'Idea';

  @override
  String get feedbackProblem => 'Problem';

  @override
  String get feedbackPartner => 'Partner with us';

  @override
  String get fieldFeedbackMessage => 'Your message';

  @override
  String get fieldFeedbackContact => 'Phone or email, for a reply (optional)';

  @override
  String feedbackLength(String used, String max) {
    return '$used of $max';
  }

  @override
  String get feedbackWhatIsSent =>
      'Only what you write here is sent, with the app version, the language and the time. Your vehicles and logs are never sent.';

  @override
  String get feedbackTestNote =>
      'Test version: this stays on your phone and is not sent to anyone.';

  @override
  String get actionSend => 'Send';

  @override
  String get feedbackSent => 'Thank you for your feedback';

  @override
  String get feedbackMessageRequired => 'Write your message first';

  @override
  String get feedbackFailed =>
      'It was not sent. Your message is still here, please try again.';

  @override
  String get feedbackNoInternet =>
      'There was no connection, so it was not sent. Your message is still here.';

  @override
  String get feedbackTooSlow =>
      'This took too long, so it was stopped. Your message is still here. You can send it again; it will not arrive twice.';

  @override
  String get feedbackMaybeSent =>
      'This message may have reached us already. We could not check, so it is still here.';

  @override
  String get countryPk => 'Pakistan';

  @override
  String get countryAe => 'United Arab Emirates';

  @override
  String get countrySa => 'Saudi Arabia';

  @override
  String get countryQa => 'Qatar';

  @override
  String get countryKw => 'Kuwait';

  @override
  String get countryOm => 'Oman';

  @override
  String get countryBh => 'Bahrain';

  @override
  String get countryGb => 'United Kingdom';

  @override
  String get countryUs => 'United States';

  @override
  String get countryCa => 'Canada';

  @override
  String get countryAu => 'Australia';

  @override
  String get countryDe => 'Germany';

  @override
  String get countryFr => 'France';

  @override
  String get countryIt => 'Italy';

  @override
  String get countryEs => 'Spain';

  @override
  String get countryNl => 'Netherlands';

  @override
  String get countryIe => 'Ireland';

  @override
  String get keypadDelete => 'Delete last digit';

  @override
  String get backupAgain =>
      'Make a new backup now and then, so newer logs are safe too.';

  @override
  String get holdFileTitle => 'Press and hold the file';

  @override
  String get holdFileBody =>
      'On this phone, a short tap only looks inside the file. Press and hold your backup until it is selected, then tap Open at the top.';

  @override
  String get aboutTitle => 'About';

  @override
  String aboutVersion(String version) {
    return 'Version $version';
  }

  @override
  String get aboutPrivacy =>
      'Your records stay on your phone, and in your own Google Drive if you turn that on. We get only the feedback you write, and crash reports and usage counts if they are on. Ads in the free version come from Google.';

  @override
  String get aboutPolicy => 'Privacy policy';

  @override
  String get aboutPolicyBody => 'Opens in your browser';

  @override
  String get aboutSupport => 'Email us';

  @override
  String get aboutLicences => 'Font and open-source licences';

  @override
  String get aboutLinkCopied =>
      'No app could open this, so the address was copied.';

  @override
  String get adLabel => 'Ad';

  @override
  String get vehicleLimitOffer =>
      'Watch a short ad to add one more. With Pro there is no limit and there are no ads. The vehicles you have stay as they are.';

  @override
  String get actionWatchAd => 'Watch an ad';

  @override
  String get adLoading => 'Loading the ad…';

  @override
  String get adClosedEarly =>
      'The ad was closed before the end, so no vehicle was unlocked.';

  @override
  String get adNotAvailable =>
      'There is no ad right now, so you can add this vehicle without one.';

  @override
  String get proTitle => 'DriveSaathi Pro';

  @override
  String get proTagline => 'Pay once. No ads, no monthly fee.';

  @override
  String get proNoAds => 'No ads anywhere in the app';

  @override
  String get proVehicles => 'As many vehicles as you like';

  @override
  String get proSupport => 'Helps us keep DriveSaathi going';

  @override
  String get proStaysFree =>
      'Logs, reports, reminders and backups stay free for everyone.';

  @override
  String get proPayment =>
      'You pay through Google Play. We never see your card.';

  @override
  String actionBuyPro(String price) {
    return 'Get Pro for $price';
  }

  @override
  String get actionGetPro => 'Get Pro';

  @override
  String get actionRestorePurchase => 'Restore purchase';

  @override
  String get proOwnedTitle => 'You have Pro';

  @override
  String get proOwnedBody =>
      'Thank you! There are no ads and no vehicle limit.';

  @override
  String get proPending =>
      'Your payment is not finished yet. Pro starts by itself as soon as Google Play has received it.';

  @override
  String get proUnavailable =>
      'Google Play did not answer, so there is no price right now. Check your internet and try again.';

  @override
  String get proFailed => 'The purchase did not go through. Please try again.';

  @override
  String get proNotFound =>
      'No Pro purchase was found for this Google account.';

  @override
  String get proCheckFailed =>
      'Google Play did not answer. Please try again later.';

  @override
  String get proTestNote => 'Test version: nothing is really bought or paid.';

  @override
  String get actionTryAgain => 'Try again';

  @override
  String get settingsStatistics => 'Share usage counts';

  @override
  String get settingsStatisticsBody =>
      'Counts steps such as a first log or a backup, so we know what helps. Never your vehicles, plates, amounts or notes.';

  @override
  String get settingsAdChoices => 'Ad choices';

  @override
  String get settingsAdChoicesBody => 'Change what you agreed to about ads.';

  @override
  String get followCountryTitle => 'Change currency and units too?';

  @override
  String followCountryBody(String country, String units) {
    return 'Usual in $country: $units.';
  }

  @override
  String get actionKeepMine => 'Keep mine';

  @override
  String changeCurrencyTitle(String currency) {
    return 'Change currency to $currency?';
  }

  @override
  String changeCurrencyBody(String currency) {
    return 'Costs you logged before keep their own currency. Totals and reports count only costs in $currency.';
  }

  @override
  String get statTotalCost => 'Total cost';

  @override
  String get statAverageMileage => 'Avg mileage';

  @override
  String fuelPriceSince(String date) {
    return 'since $date';
  }

  @override
  String firstEstimate(String amount) {
    return 'Rough estimate: about $amount of fuel a month';
  }

  @override
  String firstEstimateBasis(String distance, String mileage) {
    return 'For $distance a month at $mileage. Your own numbers replace this once you log fuel.';
  }

  @override
  String get batteryTipTitle => 'Make sure alerts arrive on time';

  @override
  String get batteryTipBody =>
      'Phones like yours stop apps to save battery, and then alerts come late. In the app settings, open Battery and let DriveSaathi run in the background.';

  @override
  String get actionOpenSettings => 'Open settings';

  @override
  String get driveTitle => 'Automatic backup';

  @override
  String get driveOffBody =>
      'Once a week, DriveSaathi can save a copy in your own Google Drive. The copy sits in a hidden folder that only this app opens. We cannot see it.';

  @override
  String get actionDriveOn => 'Back up to Google Drive';

  @override
  String get driveOn =>
      'On: a new copy every week, and sooner after many changes.';

  @override
  String driveAccount(String account) {
    return 'Google account: $account';
  }

  @override
  String driveLast(String date) {
    return 'Last copy in Google Drive: $date';
  }

  @override
  String get driveNever => 'No copy in Google Drive yet';

  @override
  String get actionDriveNow => 'Back up now';

  @override
  String get actionTurnOff => 'Turn off';

  @override
  String get driveOffAskTitle => 'Turn off automatic backup?';

  @override
  String get driveOffAskBody =>
      'The copies in Google Drive can stay, or be deleted for good. The records on this phone do not change.';

  @override
  String get actionDriveOffKeep => 'Turn off, keep the copies';

  @override
  String get actionDriveOffDelete => 'Turn off and delete the copies';

  @override
  String get driveSaved => 'Saved in your Google Drive';

  @override
  String get driveTurnedOff => 'Automatic backup is off';

  @override
  String get driveCopiesDeleted =>
      'Automatic backup is off and the copies are deleted';

  @override
  String get driveNeedsPermission =>
      'Google Drive needs your permission again. Until then no new copies are made.';

  @override
  String get driveWorking => 'Working with Google Drive…';

  @override
  String get problemDriveInternet =>
      'Google Drive could not be reached. Check your internet and try again.';

  @override
  String get problemDrivePermission =>
      'DriveSaathi does not have your permission for Google Drive.';

  @override
  String get problemDriveFull =>
      'Your Google storage is full. Free some space there and try again.';

  @override
  String get problemDriveFailed =>
      'Google Drive did not do what we asked. Please try again later.';

  @override
  String get driveFailedTitle => 'This did not work with Google Drive';

  @override
  String get restoreDriveBody =>
      'If you backed up to Google Drive before, choose one of those copies.';

  @override
  String get actionRestoreDrive => 'Restore from Google Drive';

  @override
  String get driveCopiesTitle => 'Choose a copy';

  @override
  String get driveNoCopiesTitle => 'No copy found';

  @override
  String get driveNoCopies =>
      'This Google account has no DriveSaathi copy. Perhaps you used another account.';

  @override
  String get restoreDoneDrive =>
      'Your records are back. Automatic backup to Google Drive is on.';

  @override
  String get driveTestNote =>
      'Test version: these copies stay on this phone and do not go to Google Drive.';

  @override
  String get devRemovePro => 'Remove test Pro';
}
