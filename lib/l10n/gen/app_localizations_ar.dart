// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'DriveSaathi';

  @override
  String get navHome => 'الرئيسية';

  @override
  String get navHistory => 'السجل';

  @override
  String get navReports => 'التقارير';

  @override
  String get navReminders => 'التذكيرات';

  @override
  String get navVehicles => 'المركبات';

  @override
  String get quickLogTitle => 'تسجيل سريع';

  @override
  String get actionContinue => 'متابعة';

  @override
  String get actionBack => 'رجوع';

  @override
  String get actionChange => 'تغيير';

  @override
  String get actionStart => 'ابدأ';

  @override
  String get actionSave => 'حفظ';

  @override
  String get actionSeeAll => 'عرض الكل';

  @override
  String get actionClose => 'إغلاق';

  @override
  String stepOf(int current, int total) {
    return 'الخطوة $current من $total';
  }

  @override
  String get onboardingLanguageTitle => 'اختر لغتك';

  @override
  String get onboardingLanguageBody => 'يمكنك تغييرها في أي وقت من الإعدادات.';

  @override
  String get onboardingRegionTitle => 'أكّد منطقتك';

  @override
  String get onboardingRegionAskTitle => 'أين تقود؟';

  @override
  String get regionSourceSim => 'تم التعرّف عليه من شريحة SIM';

  @override
  String get regionSourceNetwork => 'تم التعرّف عليه من شبكة الجوال';

  @override
  String get regionSourceRoaming => 'شريحتك وشبكتك من بلدين مختلفين.';

  @override
  String get regionSourceTimeZone => 'هذا تخمين، يُرجى التأكد منه.';

  @override
  String get regionSourceUnknown => 'يحدد ذلك عملتك والوحدات.';

  @override
  String get fieldCountry => 'البلد';

  @override
  String get countryPlaceholder => 'اختر بلدك';

  @override
  String get fieldCurrency => 'العملة';

  @override
  String get fieldDistanceUnit => 'المسافة';

  @override
  String get fieldEfficiencyUnit => 'عرض استهلاك الوقود';

  @override
  String get unitKilometres => 'كيلومتر';

  @override
  String get unitMiles => 'ميل';

  @override
  String get onboardingVehicleTitle => 'أضف مركبتك الأولى';

  @override
  String get onboardingVehicleBody =>
      'تبدأ التكاليف والتذكيرات من هنا. يمكنك إضافة المزيد لاحقًا.';

  @override
  String get vehicleTypeCar => 'سيارة';

  @override
  String get vehicleTypeBike => 'دراجة نارية';

  @override
  String get vehicleTypeEv => 'كهربائية';

  @override
  String get defaultVehicleNameCar => 'سيارتي';

  @override
  String get defaultVehicleNameBike => 'دراجتي';

  @override
  String get defaultVehicleNameEv => 'سيارتي الكهربائية';

  @override
  String get fieldVehicleName => 'الاسم';

  @override
  String get fieldVehicleNameHint => 'مثلًا تويوتا كامري';

  @override
  String get fieldPlate => 'رقم اللوحة (اختياري)';

  @override
  String get fieldFuelType => 'الوقود';

  @override
  String get fieldOdometer => 'قراءة العداد';

  @override
  String get fieldOdometerHint => 'الرقم الظاهر على العداد الآن';

  @override
  String get suggestedRemindersTitle => 'فعّل التذكيرات المقترحة';

  @override
  String get suggestedRemindersBody =>
      'تغيير الزيت والتأمين ورسوم المركبة، مع تنبيه قبل موعدها.';

  @override
  String get fuelPetrol => 'بنزين';

  @override
  String get fuelDiesel => 'ديزل';

  @override
  String get fuelCng => 'غاز CNG';

  @override
  String get fuelLpg => 'غاز LPG';

  @override
  String get fuelElectric => 'كهرباء';

  @override
  String get unitLitreShort => 'لتر';

  @override
  String get unitKgShort => 'كغ';

  @override
  String get unitKwhShort => 'ك.و.س';

  @override
  String get unitKmShort => 'كم';

  @override
  String get unitMiShort => 'ميل';

  @override
  String get dashboardSpentThisMonth => 'إنفاق هذا الشهر';

  @override
  String dashboardVsLastMonth(String change) {
    return '$change مقارنة بالشهر الماضي';
  }

  @override
  String statCostPerDistance(String unit) {
    return 'التكلفة لكل $unit';
  }

  @override
  String get statEfficiency => 'الاستهلاك';

  @override
  String get dueNextTitle => 'المستحق قريبًا';

  @override
  String get reminderOilChange => 'تغيير الزيت';

  @override
  String get reminderService => 'الصيانة الدورية';

  @override
  String get reminderInsurance => 'التأمين';

  @override
  String get reminderTokenTax => 'رسوم المركبة';

  @override
  String get reminderRegistration => 'تجديد التسجيل';

  @override
  String dueInDistance(String distance) {
    return 'بعد $distance';
  }

  @override
  String dueInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'بعد $days يومًا',
      few: 'بعد $days أيام',
      two: 'بعد يومين',
      one: 'غدًا',
      zero: 'مستحق اليوم',
    );
    return '$_temp0';
  }

  @override
  String get dueOverdue => 'متأخر';

  @override
  String get quickFuel => 'وقود';

  @override
  String get quickExpense => 'مصروف';

  @override
  String get quickService => 'صيانة';

  @override
  String get quickOdometer => 'العداد';

  @override
  String get spendingTitle => 'آخر 6 أشهر';

  @override
  String get legendFuel => 'الوقود';

  @override
  String get legendOther => 'تكاليف أخرى';

  @override
  String get recentActivityTitle => 'النشاط الأخير';

  @override
  String get emptyDashboardTitle => 'سجّل أول تعبئة';

  @override
  String get emptyDashboardBody =>
      'يظهر استهلاكك الفعلي وتكلفة الكيلومتر بعد تعبئتين كاملتين.';

  @override
  String get addFuelTitle => 'إضافة وقود';

  @override
  String get fieldAmountPaid => 'المبلغ المدفوع';

  @override
  String fieldPricePerUnit(String unit) {
    return 'السعر لكل $unit';
  }

  @override
  String get fieldQuantity => 'الكمية';

  @override
  String get fullTankTitle => 'تعبئة كاملة';

  @override
  String get fullTankBody =>
      'فعّلها عند ملء الخزان بالكامل. يُحسب الاستهلاك بين تعبئتين كاملتين.';

  @override
  String get fuelSaved => 'تم حفظ التعبئة';

  @override
  String get amountRequired => 'أدخل المبلغ المدفوع';

  @override
  String get categoryInsurance => 'التأمين';

  @override
  String get categoryTokenTax => 'رسوم المركبة';

  @override
  String get categoryRegistration => 'التسجيل';

  @override
  String get categoryChallan => 'مخالفة مرورية';

  @override
  String get categoryToll => 'رسوم الطرق';

  @override
  String get categoryParking => 'مواقف';

  @override
  String get categoryRepair => 'إصلاح';

  @override
  String get categoryService => 'صيانة';

  @override
  String get categoryOther => 'أخرى';

  @override
  String get settingsTitle => 'الإعدادات';

  @override
  String get settingsLanguage => 'اللغة';

  @override
  String get settingsTheme => 'المظهر';

  @override
  String get themeSystem => 'حسب الهاتف';

  @override
  String get themeLight => 'فاتح';

  @override
  String get themeDark => 'داكن';

  @override
  String get settingsDigits => 'الأرقام';

  @override
  String get digitsWestern => 'غربية (123)';

  @override
  String get digitsArabicIndic => 'عربية (١٢٣)';

  @override
  String get settingsReduceTransparency => 'تقليل الشفافية';

  @override
  String get settingsReduceTransparencyBody =>
      'استخدم أسطحًا صلبة بدل الزجاج المصنفر.';

  @override
  String get settingsRegion => 'المنطقة والوحدات';

  @override
  String get calculatedLabel => 'محسوبة تلقائيًا';

  @override
  String get quantityRequired => 'أدخل السعر أو الكمية';

  @override
  String get fieldOdometerOptional => 'قراءة العداد (اختياري)';

  @override
  String get noVehicle => 'أضف مركبة أولًا';

  @override
  String get settingsGallery => 'معرض المكوّنات';

  @override
  String get settingsGalleryBody => 'في نسخة المطوّر فقط';

  @override
  String get actionEdit => 'تعديل';

  @override
  String get actionDelete => 'حذف';

  @override
  String get actionCancel => 'إلغاء';

  @override
  String get actionUndo => 'تراجع';

  @override
  String get actionAddVehicle => 'إضافة مركبة';

  @override
  String get actionUseVehicle => 'استخدام هذه المركبة';

  @override
  String get actionManageVehicles => 'إدارة المركبات';

  @override
  String get actionClearFilters => 'مسح التصفية';

  @override
  String get actionFixReading => 'تصحيح القراءة';

  @override
  String get actionMeterReplaced => 'تم تغيير العداد';

  @override
  String get changesSaved => 'تم حفظ التغييرات';

  @override
  String get vehiclesEmptyTitle => 'لا توجد مركبات بعد';

  @override
  String get vehiclesEmptyBody =>
      'أضف سيارتك أو دراجتك لتبدأ تسجيل الوقود والمصاريف.';

  @override
  String get addVehicleTitle => 'إضافة مركبة';

  @override
  String get editVehicleTitle => 'تعديل المركبة';

  @override
  String get vehicleInUse => 'قيد الاستخدام';

  @override
  String get vehicleSaved => 'تم حفظ المركبة';

  @override
  String get vehicleDeleted => 'تم حذف المركبة';

  @override
  String deleteVehicleTitle(String name) {
    return 'حذف $name؟';
  }

  @override
  String get deleteVehicleBody =>
      'ستُخفى سجلات الوقود والمصاريف والصيانة الخاصة بها أيضًا. يمكنك التراجع خلال بضع ثوانٍ.';

  @override
  String get vehicleLimitTitle => 'تم بلوغ حد المركبات';

  @override
  String vehicleLimitBody(int count) {
    return 'تشمل الخطة المجانية حتى $count مركبات.';
  }

  @override
  String get switchVehicleTitle => 'تبديل المركبة';

  @override
  String get editFuelTitle => 'تعديل التعبئة';

  @override
  String get missedFillTitle => 'فاتتني تعبئة قبل هذه';

  @override
  String get missedFillBody =>
      'يبدأ حساب الاستهلاك من جديد عند التعبئة الكاملة التالية.';

  @override
  String get estimatedLabel => 'تقديري';

  @override
  String get fieldDate => 'التاريخ';

  @override
  String get dateToday => 'اليوم';

  @override
  String get meterLowerTitle => 'أقل من القراءة السابقة';

  @override
  String meterLowerBody(String previous) {
    return 'كانت القراءة السابقة $previous. إذا تم تغيير العداد فسيبدأ عدّ جديد من هنا، ولن يُحسب الاستهلاك عبر هذا التغيير.';
  }

  @override
  String get meterReplacedTag => 'عداد جديد';

  @override
  String get addExpenseTitle => 'إضافة مصروف';

  @override
  String get editExpenseTitle => 'تعديل المصروف';

  @override
  String get fieldCategory => 'الفئة';

  @override
  String get fieldAmount => 'المبلغ';

  @override
  String get fieldNote => 'ملاحظة (اختياري)';

  @override
  String get expenseSaved => 'تم حفظ المصروف';

  @override
  String get categoryRoadTax => 'ضريبة الطرق';

  @override
  String get categoryTrafficFine => 'مخالفة مرورية';

  @override
  String get categoryTollPlain => 'رسوم الطرق';

  @override
  String get addServiceTitle => 'إضافة صيانة';

  @override
  String get editServiceTitle => 'تعديل الصيانة';

  @override
  String get fieldServiceKind => 'ما الذي تم';

  @override
  String get serviceOilChange => 'تغيير الزيت';

  @override
  String get serviceGeneral => 'صيانة عامة';

  @override
  String get serviceTyres => 'الإطارات';

  @override
  String get serviceBattery => 'البطارية';

  @override
  String get serviceBrakes => 'الفرامل';

  @override
  String get serviceOther => 'أخرى';

  @override
  String get fieldCostOptional => 'التكلفة (اختياري)';

  @override
  String get serviceSaved => 'تم حفظ الصيانة';

  @override
  String get addOdometerTitle => 'قراءة العداد';

  @override
  String get editOdometerTitle => 'تعديل القراءة';

  @override
  String get odometerSaved => 'تم حفظ القراءة';

  @override
  String get odometerRequired => 'أدخل القراءة';

  @override
  String get historyEmptyTitle => 'لا يوجد شيء مسجّل بعد';

  @override
  String get historyEmptyBody =>
      'ستظهر هنا التعبئات والمصاريف والصيانة التي تسجّلها.';

  @override
  String get historyNoMatchTitle => 'لا توجد سجلات مطابقة';

  @override
  String get historyNoMatchBody => 'جرّب نوعًا أو مركبة أخرى.';

  @override
  String get filterAll => 'الكل';

  @override
  String get filterExpenses => 'المصاريف';

  @override
  String get allVehicles => 'كل المركبات';

  @override
  String get logDeleted => 'تم حذف السجل';

  @override
  String get partialFill => 'جزئي';

  @override
  String get fieldStartingOdometer => 'قراءة العداد عند الإضافة';

  @override
  String get dashboardMileageNeedsFull =>
      'املأ الخزان بالكامل لبدء حساب الاستهلاك.';

  @override
  String get dashboardMileageAfterNextFull =>
      'يظهر الاستهلاك بعد تعبئتك الكاملة القادمة.';

  @override
  String excludedRecords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'لم يُحتسب $count سجلًا بعملات أخرى',
      few: 'لم تُحتسب $count سجلات بعملات أخرى',
      two: 'لم يُحتسب سجلان بعملة أخرى',
      one: 'لم يُحتسب سجل واحد بعملة أخرى',
    );
    return '$_temp0';
  }

  @override
  String get valueUnknown => '—';

  @override
  String get reminderCustom => 'تذكير';

  @override
  String get remindersEmptyTitle => 'لا توجد تذكيرات بعد';

  @override
  String get remindersEmptyBody =>
      'أضف مواعيد تغيير الزيت والتأمين والرسوم، وسيذكّرك DriveSaathi في الوقت المناسب.';

  @override
  String get actionAddReminder => 'إضافة تذكير';

  @override
  String get addReminderTitle => 'تذكير جديد';

  @override
  String get editReminderTitle => 'تعديل التذكير';

  @override
  String get fieldReminderKind => 'نوع التذكير';

  @override
  String get fieldReminderName => 'الاسم';

  @override
  String get fieldReminderNameHint => 'مثلًا: غسيل السيارة';

  @override
  String get fieldTrackBy => 'التذكير حسب';

  @override
  String get trackByDate => 'التاريخ';

  @override
  String get trackByDistance => 'المسافة';

  @override
  String get trackByBoth => 'كلاهما';

  @override
  String get fieldDueDate => 'تاريخ الاستحقاق';

  @override
  String get fieldDueOdometer => 'عند قراءة العداد';

  @override
  String get fieldRepeats => 'التكرار';

  @override
  String get repeatOnce => 'مرة واحدة';

  @override
  String repeatEveryMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'كل $count شهرًا',
      few: 'كل $count أشهر',
      two: 'كل شهرين',
      one: 'كل شهر',
    );
    return '$_temp0';
  }

  @override
  String get repeatEveryYear => 'كل سنة';

  @override
  String repeatEveryDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'كل $count يومًا',
      few: 'كل $count أيام',
      two: 'كل يومين',
      one: 'كل يوم',
    );
    return '$_temp0';
  }

  @override
  String get fieldRepeatDistance => 'التكرار كل (اختياري)';

  @override
  String get fieldReminderOn => 'التنبيهات مفعّلة';

  @override
  String get reminderSaved => 'تم حفظ التذكير';

  @override
  String get reminderDeleted => 'تم حذف التذكير';

  @override
  String get reminderMarkedDone => 'تم التسجيل كمنجز';

  @override
  String get actionMarkDone => 'تسجيل كمنجز';

  @override
  String get fieldDoneOn => 'تاريخ الإنجاز';

  @override
  String get fieldDoneOdometer => 'قراءة العداد حينها (اختياري)';

  @override
  String get nextDueTitle => 'الموعد التالي';

  @override
  String get nextDueNothing =>
      'لا شيء مستحق بعد الآن. كان هذا التذكير لمرة واحدة.';

  @override
  String get actionSetDate => 'حدّد التاريخ';

  @override
  String get reminderNeedsDateHint => 'أضف التاريخ من أوراقك';

  @override
  String get stageDueSoon => 'مستحق قريبًا';

  @override
  String get stageLater => 'لاحقًا';

  @override
  String get stageNeedsDate => 'يحتاج إلى تاريخ';

  @override
  String get stageDone => 'منجز';

  @override
  String get stageOff => 'متوقف';

  @override
  String dueOnDate(String date) {
    return 'مستحق في $date';
  }

  @override
  String dueAtOdometer(String distance) {
    return 'عند $distance';
  }

  @override
  String everyDistance(String distance) {
    return 'كل $distance';
  }

  @override
  String doneOnDate(String date) {
    return 'أُنجز في $date';
  }

  @override
  String get errorDueOdometer => 'أدخل قراءة العداد التي يستحق عندها';

  @override
  String odometerNow(String distance) {
    return 'الآن: $distance';
  }

  @override
  String get notifAskTitle => 'هل تريد تنبيهات التذكير؟';

  @override
  String get notifAskBody =>
      'سننبّهك قبل 7 أيام ويوم واحد من موعد التأمين والرسوم والصيانة.';

  @override
  String get actionAllow => 'السماح';

  @override
  String get actionNotNow => 'ليس الآن';

  @override
  String get notifOffBanner => 'التنبيهات متوقفة. ستظل تذكيراتك تظهر هنا.';

  @override
  String get actionTurnOn => 'تفعيل';

  @override
  String get notifChannelName => 'التذكيرات';

  @override
  String get notifChannelDescription =>
      'تنبيهات قبل موعد التأمين والرسوم والصيانة';

  @override
  String alertDueInDays(String title, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'موعد $title بعد $days يومًا',
      few: 'موعد $title بعد $days أيام',
      two: 'موعد $title بعد يومين',
      one: 'موعد $title غدًا',
      zero: 'موعد $title اليوم',
    );
    return '$_temp0';
  }

  @override
  String alertDateBody(String vehicle, String date) {
    return '$vehicle · في $date';
  }

  @override
  String alertKmTitle(String title) {
    return 'حان موعد $title';
  }

  @override
  String alertKmBody(String vehicle, String distance) {
    return 'وصلت $vehicle إلى $distance.';
  }

  @override
  String get devRunReminderCheck => 'تشغيل فحص التذكيرات الآن';

  @override
  String devReminderCheckDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'اكتمل الفحص: $count تنبيهًا',
      few: 'اكتمل الفحص: $count تنبيهات',
      two: 'اكتمل الفحص: تنبيهان',
      one: 'اكتمل الفحص: تنبيه واحد',
      zero: 'اكتمل الفحص: لا تنبيهات',
    );
    return '$_temp0';
  }

  @override
  String get devAlertTime => 'وقت التنبيه (للمطوّرين)';

  @override
  String get periodLast6Months => '6 أشهر';

  @override
  String get periodLast12Months => '12 شهرًا';

  @override
  String get periodThisYear => 'هذا العام';

  @override
  String get periodLastYear => 'العام الماضي';

  @override
  String get reportSpent => 'المصروف في هذه الفترة';

  @override
  String reportDriven(String distance) {
    return 'قطعت $distance';
  }

  @override
  String get reportNothingInPeriod => 'لا مصاريف في هذه الفترة.';

  @override
  String get reportsEmptyTitle => 'لا تقارير بعد';

  @override
  String get reportsEmptyBody =>
      'سجّل تعبئة وقود أو مصروفًا، وستظهر هنا المجاميع والرسوم البيانية.';

  @override
  String get reportWhereTitle => 'أين ذهبت الأموال';

  @override
  String get sliceFuel => 'الوقود';

  @override
  String get sliceMaintenance => 'الصيانة والإصلاح';

  @override
  String get sliceInsuranceTax => 'التأمين والضرائب';

  @override
  String get sliceOther => 'رسوم الطرق والمخالفات وغيرها';

  @override
  String get reportMonthlyTitle => 'شهرًا بشهر';

  @override
  String get reportYearlyTitle => 'عامًا بعام';

  @override
  String get reportNotEnoughData => 'لا توجد بيانات كافية بعد.';

  @override
  String reportPerDistance(String value, String unit) {
    return '$value لكل $unit';
  }

  @override
  String reportPercent(String percent) {
    return '$percent٪';
  }

  @override
  String get reportPercentUnderOne => '⁦<1٪⁩';
}
