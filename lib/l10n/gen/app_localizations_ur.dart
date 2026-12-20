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
}
