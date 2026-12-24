// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Urdu (`ur`).
class AppLocalizationsUr extends AppLocalizations {
  AppLocalizationsUr([String locale = 'ur']) : super(locale);

  @override
  String get appTitle => 'ڈرائیو ساتھی';

  @override
  String get navHome => 'ہوم';

  @override
  String get navHistory => 'ریکارڈ';

  @override
  String get navReports => 'رپورٹس';

  @override
  String get navReminders => 'یاد دہانیاں';

  @override
  String get navVehicles => 'گاڑیاں';

  @override
  String get quickLogTitle => 'فوری اندراج';

  @override
  String get actionContinue => 'آگے بڑھیں';

  @override
  String get actionBack => 'واپس';

  @override
  String get actionChange => 'تبدیل کریں';

  @override
  String get actionStart => 'شروع کریں';

  @override
  String get actionSave => 'محفوظ کریں';

  @override
  String get actionSeeAll => 'سب دیکھیں';

  @override
  String get actionClose => 'بند کریں';

  @override
  String stepOf(int current, int total) {
    return 'مرحلہ $current از $total';
  }

  @override
  String get onboardingLanguageTitle => 'اپنی زبان منتخب کریں';

  @override
  String get onboardingLanguageBody =>
      'آپ اسے کسی بھی وقت ترتیبات میں بدل سکتے ہیں۔';

  @override
  String get onboardingRegionTitle => 'اپنے علاقے کی تصدیق کریں';

  @override
  String get onboardingRegionAskTitle => 'آپ کہاں گاڑی چلاتے ہیں؟';

  @override
  String get regionSourceSim => 'آپ کے سم کارڈ سے معلوم کیا گیا';

  @override
  String get regionSourceNetwork => 'آپ کے موبائل نیٹ ورک سے معلوم کیا گیا';

  @override
  String get regionSourceRoaming => 'آپ کی سم اور نیٹ ورک مختلف ممالک کے ہیں۔';

  @override
  String get regionSourceTimeZone => 'یہ اندازہ ہے، براہِ کرم دیکھ لیں۔';

  @override
  String get regionSourceUnknown => 'اسی سے آپ کی کرنسی اور اکائیاں طے ہوں گی۔';

  @override
  String get fieldCountry => 'ملک';

  @override
  String get countryPlaceholder => 'اپنا ملک چنیں';

  @override
  String get fieldCurrency => 'کرنسی';

  @override
  String get fieldDistanceUnit => 'فاصلہ';

  @override
  String get fieldEfficiencyUnit => 'مائلیج کس طرح دکھائیں';

  @override
  String get unitKilometres => 'کلومیٹر';

  @override
  String get unitMiles => 'میل';

  @override
  String get onboardingVehicleTitle => 'اپنی پہلی گاڑی شامل کریں';

  @override
  String get onboardingVehicleBody =>
      'اخراجات اور یاد دہانیاں یہیں سے شروع ہوتی ہیں۔ مزید گاڑیاں بعد میں شامل کر سکتے ہیں۔';

  @override
  String get vehicleTypeCar => 'کار';

  @override
  String get vehicleTypeBike => 'بائیک';

  @override
  String get vehicleTypeEv => 'الیکٹرک';

  @override
  String get defaultVehicleNameCar => 'میری کار';

  @override
  String get defaultVehicleNameBike => 'میری بائیک';

  @override
  String get defaultVehicleNameEv => 'میری الیکٹرک گاڑی';

  @override
  String get fieldVehicleName => 'نام';

  @override
  String get fieldVehicleNameHint => 'مثلاً ہونڈا سٹی';

  @override
  String get fieldPlate => 'نمبر پلیٹ (اختیاری)';

  @override
  String get fieldFuelType => 'ایندھن';

  @override
  String get fieldOdometer => 'میٹر ریڈنگ';

  @override
  String get fieldOdometerHint => 'میٹر پر اس وقت جو لکھا ہے';

  @override
  String get suggestedRemindersTitle => 'تجویز کردہ یاد دہانیاں آن کریں';

  @override
  String get suggestedRemindersBody =>
      'آئل چینج، انشورنس اور ٹوکن ٹیکس، وقت سے پہلے اطلاع کے ساتھ۔';

  @override
  String get fuelPetrol => 'پیٹرول';

  @override
  String get fuelDiesel => 'ڈیزل';

  @override
  String get fuelCng => 'سی این جی';

  @override
  String get fuelLpg => 'ایل پی جی';

  @override
  String get fuelElectric => 'بجلی';

  @override
  String get unitLitreShort => 'لیٹر';

  @override
  String get unitKgShort => 'کلو';

  @override
  String get unitKwhShort => 'kWh';

  @override
  String get unitKmShort => 'کلومیٹر';

  @override
  String get unitMiShort => 'میل';

  @override
  String get dashboardSpentThisMonth => 'اس مہینے کا خرچ';

  @override
  String dashboardVsLastMonth(String change) {
    return 'پچھلے مہینے کے مقابلے میں $change';
  }

  @override
  String statCostPerDistance(String unit) {
    return 'فی $unit خرچ';
  }

  @override
  String get statEfficiency => 'مائلیج';

  @override
  String get dueNextTitle => 'آنے والے کام';

  @override
  String get reminderOilChange => 'آئل چینج';

  @override
  String get reminderService => 'سروس';

  @override
  String get reminderInsurance => 'انشورنس';

  @override
  String get reminderTokenTax => 'ٹوکن ٹیکس';

  @override
  String get reminderRegistration => 'رجسٹریشن';

  @override
  String dueInDistance(String distance) {
    return '$distance میں';
  }

  @override
  String dueInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days دن میں',
      one: 'کل',
      zero: 'آج',
    );
    return '$_temp0';
  }

  @override
  String get dueOverdue => 'وقت گزر چکا';

  @override
  String get quickFuel => 'ایندھن';

  @override
  String get quickExpense => 'خرچہ';

  @override
  String get quickService => 'سروس';

  @override
  String get quickOdometer => 'میٹر';

  @override
  String get spendingTitle => 'پچھلے 6 مہینے';

  @override
  String get legendFuel => 'ایندھن';

  @override
  String get legendOther => 'دیگر اخراجات';

  @override
  String get recentActivityTitle => 'حالیہ اندراجات';

  @override
  String get emptyDashboardTitle => 'اپنا پہلا ایندھن درج کریں';

  @override
  String get emptyDashboardBody =>
      'دو بار ٹینک فل کرنے کے بعد آپ کا اصل مائلیج اور فی کلومیٹر خرچ نظر آئے گا۔';

  @override
  String get addFuelTitle => 'ایندھن درج کریں';

  @override
  String get fieldAmountPaid => 'ادا کی گئی رقم';

  @override
  String fieldPricePerUnit(String unit) {
    return 'فی $unit قیمت';
  }

  @override
  String get fieldQuantity => 'مقدار';

  @override
  String get fullTankTitle => 'ٹینک فل';

  @override
  String get fullTankBody =>
      'جب ٹینک پورا بھریں تو آن کریں۔ مائلیج دو فل ٹینک کے درمیان نکالا جاتا ہے۔';

  @override
  String get fuelSaved => 'ایندھن کا اندراج محفوظ ہو گیا';

  @override
  String get amountRequired => 'ادا کی گئی رقم درج کریں';

  @override
  String get categoryInsurance => 'انشورنس';

  @override
  String get categoryTokenTax => 'ٹوکن ٹیکس';

  @override
  String get categoryRegistration => 'رجسٹریشن';

  @override
  String get categoryChallan => 'چالان';

  @override
  String get categoryToll => 'ایم ٹیگ / ٹول';

  @override
  String get categoryParking => 'پارکنگ';

  @override
  String get categoryRepair => 'مرمت';

  @override
  String get categoryService => 'سروس';

  @override
  String get categoryOther => 'دیگر';

  @override
  String get settingsTitle => 'ترتیبات';

  @override
  String get settingsLanguage => 'زبان';

  @override
  String get settingsTheme => 'تھیم';

  @override
  String get themeSystem => 'فون کے مطابق';

  @override
  String get themeLight => 'لائٹ';

  @override
  String get themeDark => 'ڈارک';

  @override
  String get settingsDigits => 'ہندسے';

  @override
  String get digitsWestern => 'انگریزی (123)';

  @override
  String get digitsArabicIndic => 'عربی (١٢٣)';

  @override
  String get settingsReduceTransparency => 'شفافیت کم کریں';

  @override
  String get settingsReduceTransparencyBody =>
      'شیشے جیسی سطح کے بجائے ٹھوس سطحیں استعمال کریں۔';

  @override
  String get settingsCrashReports => 'خرابی کی رپورٹ بھیجیں';

  @override
  String get settingsCrashReportsBody =>
      'ہمیں بتاتی ہے کہ ایپ کہاں رکی۔ گاڑیاں، نمبر پلیٹ، رقم یا نوٹ کبھی نہیں بھیجے جاتے۔';

  @override
  String get settingsRegion => 'علاقہ اور اکائیاں';

  @override
  String get calculatedLabel => 'خودکار حساب';

  @override
  String get quantityRequired => 'قیمت یا مقدار درج کریں';

  @override
  String get fieldOdometerOptional => 'میٹر ریڈنگ (اختیاری)';

  @override
  String get noVehicle => 'پہلے گاڑی شامل کریں';

  @override
  String get settingsGallery => 'اجزاء کی گیلری';

  @override
  String get settingsGalleryBody => 'صرف ڈویلپر بلڈ';

  @override
  String get actionEdit => 'ترمیم کریں';

  @override
  String get actionDelete => 'حذف کریں';

  @override
  String get actionCancel => 'منسوخ کریں';

  @override
  String get actionUndo => 'واپس لیں';

  @override
  String get actionAddVehicle => 'گاڑی شامل کریں';

  @override
  String get actionUseVehicle => 'یہ گاڑی استعمال کریں';

  @override
  String get actionManageVehicles => 'گاڑیوں کا انتظام';

  @override
  String get actionClearFilters => 'فلٹر ہٹائیں';

  @override
  String get actionFixReading => 'ریڈنگ درست کریں';

  @override
  String get actionMeterReplaced => 'میٹر بدل گیا';

  @override
  String get changesSaved => 'تبدیلیاں محفوظ ہو گئیں';

  @override
  String get vehiclesEmptyTitle => 'ابھی کوئی گاڑی نہیں';

  @override
  String get vehiclesEmptyBody =>
      'ایندھن اور اخراجات لکھنے کے لیے اپنی کار یا بائیک شامل کریں۔';

  @override
  String get addVehicleTitle => 'گاڑی شامل کریں';

  @override
  String get editVehicleTitle => 'گاڑی میں ترمیم';

  @override
  String get vehicleInUse => 'زیرِ استعمال';

  @override
  String get vehicleSaved => 'گاڑی محفوظ ہو گئی';

  @override
  String get vehicleDeleted => 'گاڑی حذف ہو گئی';

  @override
  String deleteVehicleTitle(String name) {
    return '$name حذف کریں؟';
  }

  @override
  String get deleteVehicleBody =>
      'اس کے ایندھن، اخراجات اور سروس کے اندراجات بھی چھپ جائیں گے۔ آپ چند سیکنڈ تک اسے واپس لے سکتے ہیں۔';

  @override
  String get vehicleLimitTitle => 'گاڑیوں کی حد پوری ہو گئی';

  @override
  String vehicleLimitBody(int count) {
    return 'مفت پلان میں $count گاڑیوں تک کی گنجائش ہے۔';
  }

  @override
  String get switchVehicleTitle => 'گاڑی بدلیں';

  @override
  String get editFuelTitle => 'ایندھن میں ترمیم';

  @override
  String get missedFillTitle => 'اس سے پہلے والا ایندھن درج نہیں کیا';

  @override
  String get missedFillBody => 'مائلیج اگلی فل ٹینکی سے دوبارہ شروع ہو گی۔';

  @override
  String get estimatedLabel => 'اندازہ';

  @override
  String get fieldDate => 'تاریخ';

  @override
  String get dateToday => 'آج';

  @override
  String get meterLowerTitle => 'پچھلی ریڈنگ سے کم';

  @override
  String meterLowerBody(String previous) {
    return 'پچھلی ریڈنگ $previous تھی۔ اگر میٹر بدلا گیا ہے تو گنتی یہاں سے نئی شروع ہو گی، اور مائلیج میں پرانا اور نیا میٹر نہیں ملایا جائے گا۔';
  }

  @override
  String get meterReplacedTag => 'نیا میٹر';

  @override
  String get addExpenseTitle => 'خرچ شامل کریں';

  @override
  String get editExpenseTitle => 'خرچ میں ترمیم';

  @override
  String get fieldCategory => 'قسم';

  @override
  String get fieldAmount => 'رقم';

  @override
  String get fieldNote => 'نوٹ (اختیاری)';

  @override
  String get expenseSaved => 'خرچ محفوظ ہو گیا';

  @override
  String get categoryRoadTax => 'روڈ ٹیکس';

  @override
  String get categoryTrafficFine => 'ٹریفک جرمانہ';

  @override
  String get categoryTollPlain => 'ٹول';

  @override
  String get addServiceTitle => 'سروس شامل کریں';

  @override
  String get editServiceTitle => 'سروس میں ترمیم';

  @override
  String get fieldServiceKind => 'کیا کام ہوا';

  @override
  String get serviceOilChange => 'آئل چینج';

  @override
  String get serviceGeneral => 'جنرل سروس';

  @override
  String get serviceTyres => 'ٹائر';

  @override
  String get serviceBattery => 'بیٹری';

  @override
  String get serviceBrakes => 'بریک';

  @override
  String get serviceOther => 'دیگر';

  @override
  String get fieldCostOptional => 'خرچ (اختیاری)';

  @override
  String get serviceSaved => 'سروس محفوظ ہو گئی';

  @override
  String get addOdometerTitle => 'میٹر ریڈنگ';

  @override
  String get editOdometerTitle => 'ریڈنگ میں ترمیم';

  @override
  String get odometerSaved => 'ریڈنگ محفوظ ہو گئی';

  @override
  String get odometerRequired => 'ریڈنگ درج کریں';

  @override
  String get historyEmptyTitle => 'ابھی کچھ درج نہیں';

  @override
  String get historyEmptyBody =>
      'آپ کے ایندھن، اخراجات اور سروس کے اندراجات یہاں نظر آئیں گے۔';

  @override
  String get historyNoMatchTitle => 'کوئی اندراج نہیں ملا';

  @override
  String get historyNoMatchBody => 'کوئی اور قسم یا گاڑی منتخب کریں۔';

  @override
  String get filterAll => 'سب';

  @override
  String get filterExpenses => 'اخراجات';

  @override
  String get allVehicles => 'تمام گاڑیاں';

  @override
  String get logDeleted => 'اندراج حذف ہو گیا';

  @override
  String get partialFill => 'جزوی';

  @override
  String get fieldStartingOdometer => 'شامل کرتے وقت میٹر ریڈنگ';

  @override
  String get dashboardMileageNeedsFull =>
      'مائلیج جاننے کے لیے ٹینک فل کروائیں۔';

  @override
  String get dashboardMileageAfterNextFull =>
      'اگلی بار ٹینک فل کروانے کے بعد مائلیج نظر آئے گا۔';

  @override
  String excludedRecords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'دوسری کرنسی کے $count اندراجات شامل نہیں',
      one: 'دوسری کرنسی کا 1 اندراج شامل نہیں',
    );
    return '$_temp0';
  }

  @override
  String get valueUnknown => '—';

  @override
  String get reminderCustom => 'یاد دہانی';

  @override
  String get remindersEmptyTitle => 'ابھی کوئی یاد دہانی نہیں';

  @override
  String get remindersEmptyBody =>
      'آئل چینج، انشورنس اور ٹیکس کی تاریخیں شامل کریں۔ ڈرائیو ساتھی آپ کو وقت پر یاد دلائے گا۔';

  @override
  String get actionAddReminder => 'یاد دہانی شامل کریں';

  @override
  String get addReminderTitle => 'نئی یاد دہانی';

  @override
  String get editReminderTitle => 'یاد دہانی میں تبدیلی';

  @override
  String get fieldReminderKind => 'کس چیز کی یاد دہانی';

  @override
  String get fieldReminderName => 'نام';

  @override
  String get fieldReminderNameHint => 'مثلاً گاڑی کی دھلائی';

  @override
  String get fieldTrackBy => 'کس حساب سے یاد دلائیں';

  @override
  String get trackByDate => 'تاریخ';

  @override
  String get trackByDistance => 'فاصلہ';

  @override
  String get trackByBoth => 'دونوں';

  @override
  String get fieldDueDate => 'مقررہ تاریخ';

  @override
  String get fieldDueOdometer => 'اس میٹر ریڈنگ پر';

  @override
  String get fieldRepeats => 'دوبارہ';

  @override
  String get repeatOnce => 'ایک بار';

  @override
  String repeatEveryMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ہر $count مہینے',
      one: 'ہر مہینے',
    );
    return '$_temp0';
  }

  @override
  String get repeatEveryYear => 'ہر سال';

  @override
  String repeatEveryDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ہر $count دن',
      one: 'ہر روز',
    );
    return '$_temp0';
  }

  @override
  String get fieldRepeatDistance => 'اتنے فاصلے بعد دوبارہ (اختیاری)';

  @override
  String get fieldReminderOn => 'الرٹ آن';

  @override
  String get reminderSaved => 'یاد دہانی محفوظ ہو گئی';

  @override
  String get reminderDeleted => 'یاد دہانی حذف ہو گئی';

  @override
  String get reminderMarkedDone => 'مکمل درج ہو گیا';

  @override
  String get actionMarkDone => 'مکمل درج کریں';

  @override
  String get fieldDoneOn => 'کب کیا';

  @override
  String get fieldDoneOdometer => 'اس وقت میٹر ریڈنگ (اختیاری)';

  @override
  String get nextDueTitle => 'اگلی بار';

  @override
  String get nextDueNothing =>
      'مزید کچھ باقی نہیں۔ یہ یاد دہانی ایک بار کے لیے تھی۔';

  @override
  String get actionSetDate => 'تاریخ درج کریں';

  @override
  String get reminderNeedsDateHint => 'اپنے کاغذات سے تاریخ درج کریں';

  @override
  String get stageDueSoon => 'جلد';

  @override
  String get stageLater => 'بعد میں';

  @override
  String get stageNeedsDate => 'تاریخ درکار';

  @override
  String get stageDone => 'مکمل';

  @override
  String get stageOff => 'بند';

  @override
  String dueOnDate(String date) {
    return '$date کو';
  }

  @override
  String dueAtOdometer(String distance) {
    return '$distance پر';
  }

  @override
  String everyDistance(String distance) {
    return 'ہر $distance';
  }

  @override
  String doneOnDate(String date) {
    return '$date کو مکمل';
  }

  @override
  String get errorDueOdometer => 'وہ میٹر ریڈنگ درج کریں جس پر یہ واجب ہو';

  @override
  String odometerNow(String distance) {
    return 'ابھی: $distance';
  }

  @override
  String get notifAskTitle => 'یاد دہانی کے الرٹ چاہییں؟';

  @override
  String get notifAskBody =>
      'انشورنس، ٹیکس اور سروس سے 7 دن اور 1 دن پہلے ہم آپ کو الرٹ کریں گے۔';

  @override
  String get actionAllow => 'اجازت دیں';

  @override
  String get actionNotNow => 'ابھی نہیں';

  @override
  String get notifOffBanner =>
      'الرٹ بند ہیں۔ آپ کی یاد دہانیاں یہاں پھر بھی نظر آئیں گی۔';

  @override
  String get actionTurnOn => 'آن کریں';

  @override
  String get notifChannelName => 'یاد دہانیاں';

  @override
  String get notifChannelDescription => 'انشورنس، ٹیکس اور سروس سے پہلے الرٹ';

  @override
  String alertDueInDays(String title, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$title $days دن میں ہے',
      one: '$title کل ہے',
      zero: '$title آج ہے',
    );
    return '$_temp0';
  }

  @override
  String alertDateBody(String vehicle, String date) {
    return '$vehicle · $date کو';
  }

  @override
  String alertKmTitle(String title) {
    return '$title کا وقت ہو گیا';
  }

  @override
  String alertKmBody(String vehicle, String distance) {
    return '$vehicle $distance تک پہنچ گئی ہے۔';
  }

  @override
  String get devRunReminderCheck => 'یاد دہانی کی جانچ ابھی چلائیں';

  @override
  String devReminderCheckDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'جانچ مکمل: $count الرٹ',
      zero: 'جانچ مکمل: کوئی الرٹ نہیں',
    );
    return '$_temp0';
  }

  @override
  String get devAlertTime => 'الرٹ کا وقت (ڈیولپر)';

  @override
  String get devTestError => 'آزمائشی خرابی بنائیں';

  @override
  String get periodLast6Months => '6 ماہ';

  @override
  String get periodLast12Months => '12 ماہ';

  @override
  String get periodThisYear => 'اس سال';

  @override
  String get periodLastYear => 'پچھلا سال';

  @override
  String get reportSpent => 'اس مدت میں خرچ';

  @override
  String reportDriven(String distance) {
    return '$distance کا سفر';
  }

  @override
  String get reportNothingInPeriod => 'اس مدت میں کوئی خرچ نہیں۔';

  @override
  String get reportsEmptyTitle => 'ابھی کوئی رپورٹ نہیں';

  @override
  String get reportsEmptyBody =>
      'فیول یا کوئی خرچ درج کریں، آپ کے کل اور چارٹ یہاں نظر آئیں گے۔';

  @override
  String get reportWhereTitle => 'پیسہ کہاں گیا';

  @override
  String get sliceFuel => 'فیول';

  @override
  String get sliceMaintenance => 'مرمت اور دیکھ بھال';

  @override
  String get sliceInsuranceTax => 'انشورنس اور ٹیکس';

  @override
  String get sliceOther => 'ٹول، جرمانے اور دیگر';

  @override
  String get reportMonthlyTitle => 'ماہ بہ ماہ';

  @override
  String get reportYearlyTitle => 'سال بہ سال';

  @override
  String get reportNotEnoughData => 'ابھی کافی ڈیٹا نہیں۔';

  @override
  String reportPerDistance(String value, String unit) {
    return '$value فی $unit';
  }

  @override
  String reportPercent(String percent) {
    return '$percent%';
  }

  @override
  String get reportPercentUnderOne => '⁦<1%⁩';

  @override
  String get backupTitle => 'بیک اپ اور بحالی';

  @override
  String get backupNever => 'ابھی تک کوئی بیک اپ نہیں';

  @override
  String backupLast(String date) {
    return 'آخری بیک اپ: $date';
  }

  @override
  String get backupWhy =>
      'آپ کا ریکارڈ صرف اسی فون پر ہے۔ اس کی ایک کاپی کہیں اور رکھیں، تاکہ فون بدلنے یا گم ہونے پر سب کچھ واپس لا سکیں۔';

  @override
  String get backupContents =>
      'فائل میں آپ کی گاڑیاں، نمبر پلیٹ، تمام اندراجات بمع خرچ اور نوٹ، یاد دہانیاں اور ترتیبات ہوتی ہیں۔ یہ فائل جس کے پاس ہو، وہ اسے پڑھ سکتا ہے۔';

  @override
  String get actionShareBackup => 'بیک اپ شیئر کریں';

  @override
  String get actionSaveBackup => 'فون میں محفوظ کریں';

  @override
  String get backupMaking => 'بیک اپ بن رہا ہے…';

  @override
  String get backupShared => 'بیک اپ شیئر ہو گیا';

  @override
  String get backupSaved => 'بیک اپ محفوظ ہو گیا';

  @override
  String get backupFailedTitle => 'بیک اپ نہیں بن سکا';

  @override
  String get backupUnchanged => 'آپ کا ریکارڈ محفوظ ہے۔';

  @override
  String get restoreHeading => 'بحالی';

  @override
  String get actionRestoreFile => 'فائل سے بحال کریں';

  @override
  String get restoreFileBody =>
      'ڈرائیو ساتھی کی بیک اپ فائل چنیں۔ کچھ بھی بدلنے سے پہلے آپ کو دکھایا جائے گا کہ اس میں کیا ہے۔';

  @override
  String get restoreChecking => 'فائل کی جانچ ہو رہی ہے…';

  @override
  String get restoreAskTitle => 'یہ بیک اپ بحال کریں؟';

  @override
  String get restoreMadeOn => 'بنانے کی تاریخ';

  @override
  String get restoreLogs => 'اندراجات';

  @override
  String restoreReplaces(String vehicles, String logs) {
    return 'اس فون پر ابھی جو کچھ ہے سب بدل جائے گا: $vehicles اور $logs۔ پرانا اور نیا ریکارڈ ملایا نہیں جائے گا۔';
  }

  @override
  String countVehicles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count گاڑیاں',
      one: '1 گاڑی',
    );
    return '$_temp0';
  }

  @override
  String countLogs(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count اندراجات',
      one: '1 اندراج',
    );
    return '$_temp0';
  }

  @override
  String get restoreCanUndo =>
      'ایک حفاظتی کاپی 7 دن تک رکھی جائے گی، تاکہ آپ اسے واپس لے سکیں۔';

  @override
  String get restoreNothingHere =>
      'اس فون پر ابھی کوئی ریکارڈ نہیں، اس لیے کچھ ضائع نہیں ہو گا۔';

  @override
  String get actionRestore => 'بحال کریں';

  @override
  String get restoreWorking => 'بحال ہو رہا ہے…';

  @override
  String get restoreDone => 'بیک اپ بحال ہو گیا';

  @override
  String get restoreFailedTitle => 'یہ فائل بحال نہیں ہو سکتی';

  @override
  String get restoreUnchanged => 'آپ کے فون پر کچھ نہیں بدلا۔';

  @override
  String get actionUndoRestore => 'بحالی واپس لیں';

  @override
  String undoRestoreBody(String date, String until) {
    return '$date کو بحال کیا گیا۔ اس سے پہلے کا ریکارڈ آپ $until تک واپس لا سکتے ہیں۔';
  }

  @override
  String get undoRestoreAskTitle => 'بحالی واپس لیں؟';

  @override
  String get undoRestoreAskBody =>
      'آپ کا پہلے والا ریکارڈ واپس آ جائے گا۔ بحالی کے بعد جو کچھ آپ نے شامل کیا وہ ختم ہو جائے گا۔';

  @override
  String get undoRestoreDone => 'آپ کا پہلے والا ریکارڈ واپس آ گیا';

  @override
  String get undoRestoreFailedTitle => 'بحالی واپس نہیں ہو سکی';

  @override
  String get problemUnreadable =>
      'فائل نہیں کھل سکی۔ پہلے اسے فون میں محفوظ کریں، پھر دوبارہ چنیں۔';

  @override
  String problemNotZip(String name) {
    return 'یہ ڈرائیو ساتھی کا بیک اپ نہیں ہے۔ ایسی فائل چنیں جس کا نام $name جیسا ہو۔';
  }

  @override
  String problemNotBackup(String name) {
    return 'یہ زپ فائل ڈرائیو ساتھی کی بنائی ہوئی نہیں ہے۔ ایسی فائل چنیں جس کا نام $name جیسا ہو۔';
  }

  @override
  String get problemCutOff =>
      'فائل کا کچھ حصہ غائب ہے۔ اسے دوبارہ ڈاؤن لوڈ یا کاپی کریں۔';

  @override
  String get problemNewerVersion =>
      'یہ بیک اپ ڈرائیو ساتھی کے نئے ورژن کا ہے۔ پہلے ایپ اپ ڈیٹ کریں۔';

  @override
  String get problemTooLarge =>
      'یہ فائل ڈرائیو ساتھی کے بیک اپ کے لیے بہت بڑی ہے۔';

  @override
  String get problemUnexpectedFiles =>
      'فائل میں ایسی چیزیں ہیں جو بیک اپ میں نہیں ہوتیں، اس لیے اسے نہیں کھولا گیا۔';

  @override
  String get problemChecksum =>
      'بننے کے بعد یہ فائل بدل گئی ہے یا خراب ہو گئی ہے۔ بیک اپ کی کوئی اور کاپی استعمال کریں۔';

  @override
  String get problemDamagedRecords =>
      'اس فائل کا ریکارڈ خراب ہے۔ کوئی پرانا بیک اپ استعمال کریں۔';

  @override
  String get problemNoSpace =>
      'آپ کے فون میں جگہ نہیں بچی۔ کچھ جگہ خالی کر کے دوبارہ کوشش کریں۔';

  @override
  String get problemFailed => 'کچھ غلط ہو گیا۔ براہِ کرم دوبارہ کوشش کریں۔';

  @override
  String get actionChooseAnother => 'کوئی اور فائل چنیں';

  @override
  String get feedbackTitle => 'رائے بھیجیں';

  @override
  String get feedbackBody => 'ہمیں بتائیں کیا شامل کریں یا کیا ٹھیک کریں۔';

  @override
  String get feedbackIdea => 'تجویز';

  @override
  String get feedbackProblem => 'مسئلہ';

  @override
  String get feedbackPartner => 'ہمارے ساتھ کام';

  @override
  String get fieldFeedbackMessage => 'آپ کا پیغام';

  @override
  String get fieldFeedbackContact => 'جواب کے لیے فون یا ای میل (اختیاری)';

  @override
  String feedbackLength(String used, String max) {
    return '$max میں سے $used';
  }

  @override
  String get feedbackWhatIsSent =>
      'صرف وہی بھیجا جاتا ہے جو آپ یہاں لکھتے ہیں، ساتھ میں ایپ کا ورژن، زبان اور وقت۔ آپ کی گاڑیاں اور اندراجات کبھی نہیں بھیجے جاتے۔';

  @override
  String get feedbackTestNote =>
      'آزمائشی ورژن: یہ آپ کے فون میں ہی رہے گا اور کسی کو نہیں بھیجا جائے گا۔';

  @override
  String get actionSend => 'بھیجیں';

  @override
  String get feedbackSent => 'آپ کی رائے کا شکریہ';

  @override
  String get feedbackMessageRequired => 'پہلے اپنا پیغام لکھیں';

  @override
  String get feedbackFailed =>
      'نہیں بھیجا جا سکا۔ آپ کا پیغام یہیں موجود ہے، براہِ کرم دوبارہ کوشش کریں۔';

  @override
  String get feedbackNoInternet =>
      'رابطہ نہیں ہو سکا، اس لیے پیغام نہیں بھیجا گیا۔ آپ کا پیغام یہیں موجود ہے۔';

  @override
  String get feedbackTooSlow =>
      'اس میں بہت دیر لگ رہی تھی، اس لیے روک دیا گیا۔ آپ کا پیغام یہیں موجود ہے۔ دوبارہ بھیج سکتے ہیں، یہ دو بار نہیں پہنچے گا۔';

  @override
  String get feedbackMaybeSent =>
      'ہو سکتا ہے یہ پیغام ہمیں پہلے ہی مل چکا ہو۔ ہم تصدیق نہیں کر سکے، اس لیے یہ یہیں موجود ہے۔';

  @override
  String get countryPk => 'پاکستان';

  @override
  String get countryAe => 'متحدہ عرب امارات';

  @override
  String get countrySa => 'سعودی عرب';

  @override
  String get countryQa => 'قطر';

  @override
  String get countryKw => 'کویت';

  @override
  String get countryOm => 'عمان';

  @override
  String get countryBh => 'بحرین';

  @override
  String get countryGb => 'برطانیہ';

  @override
  String get countryUs => 'امریکہ';

  @override
  String get countryCa => 'کینیڈا';

  @override
  String get countryAu => 'آسٹریلیا';

  @override
  String get countryDe => 'جرمنی';

  @override
  String get countryFr => 'فرانس';

  @override
  String get countryIt => 'اٹلی';

  @override
  String get countryEs => 'اسپین';

  @override
  String get countryNl => 'نیدرلینڈز';

  @override
  String get countryIe => 'آئرلینڈ';

  @override
  String get keypadDelete => 'آخری ہندسہ مٹائیں';

  @override
  String get backupAgain =>
      'وقتاً فوقتاً نیا بیک اپ بناتے رہیں، تاکہ نئے اندراجات بھی محفوظ رہیں۔';

  @override
  String get holdFileTitle => 'فائل کو دبا کر رکھیں';

  @override
  String get holdFileBody =>
      'اس فون پر ہلکا سا ٹیپ صرف فائل کو اندر سے دکھاتا ہے۔ اپنے بیک اپ کو منتخب ہونے تک دبا کر رکھیں، پھر اوپر Open یا \"کھولیں\" پر ٹیپ کریں۔';

  @override
  String get aboutTitle => 'ایپ کے بارے میں';

  @override
  String aboutVersion(String version) {
    return 'ورژن $version';
  }

  @override
  String get aboutPrivacy =>
      'آپ کا ریکارڈ آپ کے فون میں رہتا ہے، اور اگر آپ آن کریں تو آپ کی اپنی گوگل ڈرائیو میں بھی۔ ہمیں صرف آپ کی لکھی ہوئی رائے ملتی ہے، اور خرابی کی رپورٹ اور استعمال کی گنتی اگر وہ آن ہوں۔ مفت ورژن کے اشتہار گوگل کی طرف سے آتے ہیں۔';

  @override
  String get aboutPolicy => 'رازداری کی پالیسی';

  @override
  String get aboutPolicyBody => 'آپ کے براؤزر میں کھلے گی';

  @override
  String get aboutSupport => 'ہمیں ای میل کریں';

  @override
  String get aboutLicences => 'فونٹ اور اوپن سورس لائسنس';

  @override
  String get aboutLinkCopied =>
      'کوئی ایپ اسے کھول نہ سکی، اس لیے پتہ کاپی کر دیا گیا۔';

  @override
  String get adLabel => 'اشتہار';

  @override
  String get vehicleLimitOffer =>
      'ایک اور گاڑی شامل کرنے کے لیے مختصر اشتہار دیکھیں۔ پرو میں نہ کوئی حد ہے نہ اشتہار۔ آپ کی موجودہ گاڑیاں ویسی ہی رہیں گی۔';

  @override
  String get actionWatchAd => 'اشتہار دیکھیں';

  @override
  String get adLoading => 'اشتہار آ رہا ہے…';

  @override
  String get adClosedEarly =>
      'اشتہار پورا ہونے سے پہلے بند ہو گیا، اس لیے گاڑی شامل نہیں کی جا سکی۔';

  @override
  String get adNotAvailable =>
      'اس وقت کوئی اشتہار نہیں، اس لیے آپ یہ گاڑی بغیر اشتہار کے شامل کر سکتے ہیں۔';

  @override
  String get proTitle => 'ڈرائیو ساتھی پرو';

  @override
  String get proTagline => 'ایک بار ادائیگی۔ نہ اشتہار، نہ ماہانہ فیس۔';

  @override
  String get proNoAds => 'پوری ایپ میں کوئی اشتہار نہیں';

  @override
  String get proVehicles => 'جتنی چاہیں اتنی گاڑیاں';

  @override
  String get proSupport => 'ڈرائیو ساتھی کو چلتا رکھنے میں مدد';

  @override
  String get proStaysFree =>
      'اندراجات، رپورٹس، یاد دہانیاں اور بیک اپ سب کے لیے مفت رہیں گے۔';

  @override
  String get proPayment =>
      'ادائیگی گوگل پلے سے ہوتی ہے۔ ہم آپ کا کارڈ کبھی نہیں دیکھتے۔';

  @override
  String actionBuyPro(String price) {
    return '$price میں پرو لیں';
  }

  @override
  String get actionGetPro => 'پرو لیں';

  @override
  String get actionRestorePurchase => 'خریداری بحال کریں';

  @override
  String get proOwnedTitle => 'آپ کے پاس پرو ہے';

  @override
  String get proOwnedBody => 'شکریہ! اب نہ کوئی اشتہار ہے نہ گاڑیوں کی حد۔';

  @override
  String get proPending =>
      'آپ کی ادائیگی ابھی مکمل نہیں ہوئی۔ گوگل پلے کو رقم ملتے ہی پرو خود شروع ہو جائے گا۔';

  @override
  String get proUnavailable =>
      'گوگل پلے سے جواب نہیں ملا، اس لیے ابھی قیمت دستیاب نہیں۔ انٹرنیٹ دیکھ کر دوبارہ کوشش کریں۔';

  @override
  String get proFailed =>
      'خریداری مکمل نہیں ہو سکی۔ براہ کرم دوبارہ کوشش کریں۔';

  @override
  String get proNotFound => 'اس گوگل اکاؤنٹ پر پرو کی کوئی خریداری نہیں ملی۔';

  @override
  String get proCheckFailed =>
      'گوگل پلے سے جواب نہیں ملا۔ براہ کرم بعد میں کوشش کریں۔';

  @override
  String get proTestNote =>
      'آزمائشی ورژن: اصل میں نہ کچھ خریدا جاتا ہے نہ رقم کٹتی ہے۔';

  @override
  String get actionTryAgain => 'دوبارہ کوشش کریں';

  @override
  String get settingsStatistics => 'استعمال کی گنتی بھیجیں';

  @override
  String get settingsStatisticsBody =>
      'صرف یہ گنتا ہے کہ پہلا اندراج یا بیک اپ جیسے کام ہوئے، تاکہ ہمیں پتہ چلے کہ کیا کام آ رہا ہے۔ گاڑیاں، نمبر پلیٹ، رقم یا نوٹ کبھی نہیں بھیجے جاتے۔';

  @override
  String get settingsAdChoices => 'اشتہارات کی ترجیحات';

  @override
  String get settingsAdChoicesBody =>
      'اشتہارات کے بارے میں اپنی اجازت تبدیل کریں۔';

  @override
  String get followCountryTitle => 'کرنسی اور اکائیاں بھی بدلیں؟';

  @override
  String followCountryBody(String country, String units) {
    return '$country میں عام طور پر: $units۔';
  }

  @override
  String get actionKeepMine => 'میری رہنے دیں';

  @override
  String changeCurrencyTitle(String currency) {
    return 'کرنسی $currency کر دیں؟';
  }

  @override
  String changeCurrencyBody(String currency) {
    return 'پہلے درج کیے گئے خرچ اپنی ہی کرنسی میں رہیں گے۔ مجموعے اور رپورٹس میں صرف $currency والے خرچ شامل ہوں گے۔';
  }

  @override
  String get statTotalCost => 'کل خرچ';

  @override
  String get statAverageMileage => 'اوسط مائلیج';

  @override
  String fuelPriceSince(String date) {
    return '$date سے';
  }

  @override
  String firstEstimate(String amount) {
    return 'موٹا اندازہ: مہینے میں تقریباً $amount کا ایندھن';
  }

  @override
  String firstEstimateBasis(String distance, String mileage) {
    return 'مہینے میں $distance اور مائلیج $mileage کے حساب سے۔ ایندھن درج کرتے ہی اس کی جگہ آپ کے اپنے اعداد آ جائیں گے۔';
  }

  @override
  String get batteryTipTitle => 'یقینی بنائیں کہ الرٹ وقت پر آئیں';

  @override
  String get batteryTipBody =>
      'آپ جیسے فون بیٹری بچانے کے لیے ایپس بند کر دیتے ہیں، پھر الرٹ دیر سے آتے ہیں۔ ایپ کی ترتیبات میں بیٹری کھولیں اور ڈرائیو ساتھی کو پس منظر میں چلنے دیں۔';

  @override
  String get actionOpenSettings => 'ترتیبات کھولیں';

  @override
  String get driveTitle => 'خودکار بیک اپ';

  @override
  String get driveOffBody =>
      'ہفتے میں ایک بار ڈرائیو ساتھی آپ کی اپنی گوگل ڈرائیو میں ایک کاپی رکھ سکتا ہے۔ یہ کاپی ایک چھپے ہوئے فولڈر میں رہتی ہے جسے صرف یہ ایپ کھولتی ہے۔ ہم اسے نہیں دیکھ سکتے۔';

  @override
  String get actionDriveOn => 'گوگل ڈرائیو میں بیک اپ لیں';

  @override
  String get driveOn =>
      'آن ہے: ہر ہفتے نئی کاپی، اور زیادہ تبدیلیوں پر اس سے پہلے۔';

  @override
  String driveAccount(String account) {
    return 'گوگل اکاؤنٹ: $account';
  }

  @override
  String driveLast(String date) {
    return 'گوگل ڈرائیو میں آخری کاپی: $date';
  }

  @override
  String get driveNever => 'گوگل ڈرائیو میں ابھی کوئی کاپی نہیں';

  @override
  String get actionDriveNow => 'ابھی بیک اپ لیں';

  @override
  String get actionTurnOff => 'بند کریں';

  @override
  String get driveOffAskTitle => 'خودکار بیک اپ بند کریں؟';

  @override
  String get driveOffAskBody =>
      'گوگل ڈرائیو کی کاپیاں رہ سکتی ہیں، یا ہمیشہ کے لیے حذف ہو سکتی ہیں۔ اس فون کا ریکارڈ نہیں بدلے گا۔';

  @override
  String get actionDriveOffKeep => 'بند کریں، کاپیاں رہنے دیں';

  @override
  String get actionDriveOffDelete => 'بند کریں اور کاپیاں حذف کریں';

  @override
  String get driveSaved => 'آپ کی گوگل ڈرائیو میں محفوظ ہو گیا';

  @override
  String get driveTurnedOff => 'خودکار بیک اپ بند ہے';

  @override
  String get driveCopiesDeleted =>
      'خودکار بیک اپ بند ہے اور کاپیاں حذف ہو گئیں';

  @override
  String get driveNeedsPermission =>
      'گوگل ڈرائیو کو دوبارہ آپ کی اجازت چاہیے۔ تب تک کوئی نئی کاپی نہیں بنے گی۔';

  @override
  String get driveWorking => 'گوگل ڈرائیو سے رابطہ جاری ہے…';

  @override
  String get problemDriveInternet =>
      'گوگل ڈرائیو سے رابطہ نہیں ہو سکا۔ انٹرنیٹ دیکھ کر دوبارہ کوشش کریں۔';

  @override
  String get problemDrivePermission =>
      'ڈرائیو ساتھی کے پاس گوگل ڈرائیو کے لیے آپ کی اجازت نہیں ہے۔';

  @override
  String get problemDriveFull =>
      'آپ کی گوگل اسٹوریج بھر چکی ہے۔ وہاں کچھ جگہ خالی کر کے دوبارہ کوشش کریں۔';

  @override
  String get problemDriveFailed =>
      'گوگل ڈرائیو نے یہ کام مکمل نہیں کیا۔ براہ کرم بعد میں کوشش کریں۔';

  @override
  String get driveFailedTitle => 'گوگل ڈرائیو کے ساتھ یہ نہیں ہو سکا';

  @override
  String get restoreDriveBody =>
      'اگر آپ نے پہلے گوگل ڈرائیو میں بیک اپ لیا تھا تو ان میں سے ایک کاپی چنیں۔';

  @override
  String get actionRestoreDrive => 'گوگل ڈرائیو سے بحال کریں';

  @override
  String get driveCopiesTitle => 'ایک کاپی چنیں';

  @override
  String get driveNoCopiesTitle => 'کوئی کاپی نہیں ملی';

  @override
  String get driveNoCopies =>
      'اس گوگل اکاؤنٹ میں ڈرائیو ساتھی کی کوئی کاپی نہیں۔ شاید آپ نے کوئی اور اکاؤنٹ استعمال کیا تھا۔';

  @override
  String get restoreDoneDrive =>
      'آپ کا ریکارڈ واپس آ گیا۔ گوگل ڈرائیو میں خودکار بیک اپ آن ہے۔';

  @override
  String get driveTestNote =>
      'آزمائشی ورژن: یہ کاپیاں اسی فون میں رہتی ہیں، گوگل ڈرائیو میں نہیں جاتیں۔';

  @override
  String get devRemovePro => 'آزمائشی پرو ہٹائیں';
}
