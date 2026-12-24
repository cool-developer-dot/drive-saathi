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
      other: 'بعد $days يوم',
      many: 'بعد $days يومًا',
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
  String get settingsCrashReports => 'إرسال تقارير الأعطال';

  @override
  String get settingsCrashReportsBody =>
      'تبيّن لنا أين تعطّل التطبيق. لا تتضمن أبدًا مركباتك أو لوحاتها أو المبالغ أو الملاحظات.';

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
      other: 'لم يُحتسب $count سجل بعملات أخرى',
      many: 'لم يُحتسب $count سجلًا بعملات أخرى',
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
      other: 'كل $count شهر',
      many: 'كل $count شهرًا',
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
      other: 'كل $count يوم',
      many: 'كل $count يومًا',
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
      other: 'موعد $title بعد $days يوم',
      many: 'موعد $title بعد $days يومًا',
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
      other: 'اكتمل الفحص: $count تنبيه',
      many: 'اكتمل الفحص: $count تنبيهًا',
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
  String get devTestError => 'إحداث خطأ تجريبي';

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

  @override
  String get backupTitle => 'النسخ الاحتياطي والاستعادة';

  @override
  String get backupNever => 'لا توجد نسخة احتياطية بعد';

  @override
  String backupLast(String date) {
    return 'آخر نسخة احتياطية: $date';
  }

  @override
  String get backupWhy =>
      'سجلاتك موجودة على هذا الهاتف فقط. احتفظ بنسخة في مكان آخر لتستعيدها إذا غيّرت هاتفك أو فقدته.';

  @override
  String get backupContents =>
      'يحتوي الملف على مركباتك وأرقام اللوحات وكل السجلات بتكاليفها وملاحظاتها، وتذكيراتك وإعداداتك. كل من لديه الملف يمكنه قراءته.';

  @override
  String get actionShareBackup => 'مشاركة النسخة الاحتياطية';

  @override
  String get actionSaveBackup => 'حفظ على الهاتف';

  @override
  String get backupMaking => 'جارٍ إنشاء النسخة…';

  @override
  String get backupShared => 'تمت مشاركة النسخة الاحتياطية';

  @override
  String get backupSaved => 'تم حفظ النسخة الاحتياطية';

  @override
  String get backupFailedTitle => 'لم يتم إنشاء النسخة الاحتياطية';

  @override
  String get backupUnchanged => 'سجلاتك بأمان.';

  @override
  String get restoreHeading => 'الاستعادة';

  @override
  String get actionRestoreFile => 'الاستعادة من ملف';

  @override
  String get restoreFileBody =>
      'اختر ملف نسخة احتياطية من DriveSaathi. سترى محتواه قبل أن يتغيّر أي شيء.';

  @override
  String get restoreChecking => 'جارٍ فحص الملف…';

  @override
  String get restoreAskTitle => 'هل تريد استعادة هذه النسخة؟';

  @override
  String get restoreMadeOn => 'تاريخ الإنشاء';

  @override
  String get restoreLogs => 'السجلات';

  @override
  String restoreReplaces(String vehicles, String logs) {
    return 'سيُستبدل كل ما على هذا الهاتف الآن: $vehicles و$logs. لن يُدمج شيء.';
  }

  @override
  String countVehicles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مركبة',
      many: '$count مركبة',
      few: '$count مركبات',
      two: 'مركبتان',
      one: 'مركبة واحدة',
      zero: 'لا مركبات',
    );
    return '$_temp0';
  }

  @override
  String countLogs(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count سجل',
      many: '$count سجلًا',
      few: '$count سجلات',
      two: 'سجلان',
      one: 'سجل واحد',
      zero: 'لا سجلات',
    );
    return '$_temp0';
  }

  @override
  String get restoreCanUndo =>
      'نحتفظ بنسخة أمان لمدة 7 أيام لتتمكن من التراجع.';

  @override
  String get restoreNothingHere =>
      'لا توجد سجلات على هذا الهاتف بعد، لذا لن يضيع شيء.';

  @override
  String get actionRestore => 'استعادة';

  @override
  String get restoreWorking => 'جارٍ الاستعادة…';

  @override
  String get restoreDone => 'تمت استعادة النسخة الاحتياطية';

  @override
  String get restoreFailedTitle => 'لا يمكن استعادة هذا الملف';

  @override
  String get restoreUnchanged => 'لم يتغيّر شيء على هاتفك.';

  @override
  String get actionUndoRestore => 'التراجع عن الاستعادة';

  @override
  String undoRestoreBody(String date, String until) {
    return 'تمت الاستعادة في $date. يمكنك إرجاع ما كان هنا قبلها حتى $until.';
  }

  @override
  String get undoRestoreAskTitle => 'هل تريد التراجع عن الاستعادة؟';

  @override
  String get undoRestoreAskBody =>
      'ستعود سجلاتك السابقة، وسيُحذف كل ما أضفته بعد الاستعادة.';

  @override
  String get undoRestoreDone => 'عادت سجلاتك السابقة';

  @override
  String get undoRestoreFailedTitle => 'تعذّر التراجع عن الاستعادة';

  @override
  String get problemUnreadable =>
      'تعذّر فتح الملف. احفظه على هاتفك أولًا ثم اختره من جديد.';

  @override
  String problemNotZip(String name) {
    return 'هذا الملف ليس نسخة احتياطية من DriveSaathi. اختر ملفًا اسمه مثل $name.';
  }

  @override
  String problemNotBackup(String name) {
    return 'ملف zip هذا لم يُنشئه DriveSaathi. اختر ملفًا اسمه مثل $name.';
  }

  @override
  String get problemCutOff => 'جزء من الملف مفقود. نزّله أو انسخه من جديد.';

  @override
  String get problemNewerVersion =>
      'أُنشئت هذه النسخة بإصدار أحدث من DriveSaathi. حدّث التطبيق أولًا.';

  @override
  String get problemTooLarge =>
      'الملف أكبر من أن يكون نسخة احتياطية من DriveSaathi.';

  @override
  String get problemUnexpectedFiles =>
      'يحتوي الملف على أشياء لا توجد في النسخ الاحتياطية، لذلك لم يُفتح.';

  @override
  String get problemChecksum =>
      'تغيّر الملف أو تلف بعد إنشائه. استخدم نسخة أخرى منه.';

  @override
  String get problemDamagedRecords =>
      'السجلات في هذا الملف تالفة. استخدم نسخة احتياطية أقدم.';

  @override
  String get problemNoSpace =>
      'مساحة هاتفك ممتلئة. أفرغ بعض المساحة وحاول من جديد.';

  @override
  String get problemFailed => 'حدث خطأ ما. يُرجى المحاولة من جديد.';

  @override
  String get actionChooseAnother => 'اختيار ملف آخر';

  @override
  String get feedbackTitle => 'إرسال ملاحظات';

  @override
  String get feedbackBody => 'أخبرنا بما نضيفه أو نصلحه.';

  @override
  String get feedbackIdea => 'فكرة';

  @override
  String get feedbackProblem => 'مشكلة';

  @override
  String get feedbackPartner => 'الشراكة معنا';

  @override
  String get fieldFeedbackMessage => 'رسالتك';

  @override
  String get fieldFeedbackContact => 'هاتف أو بريد إلكتروني للرد (اختياري)';

  @override
  String feedbackLength(String used, String max) {
    return '$used من $max';
  }

  @override
  String get feedbackWhatIsSent =>
      'لا يُرسل إلا ما تكتبه هنا، مع إصدار التطبيق ولغته والوقت. لا تُرسل مركباتك وسجلاتك أبدًا.';

  @override
  String get feedbackTestNote =>
      'نسخة تجريبية: يبقى هذا على هاتفك ولا يُرسل إلى أحد.';

  @override
  String get actionSend => 'إرسال';

  @override
  String get feedbackSent => 'شكرًا على ملاحظاتك';

  @override
  String get feedbackMessageRequired => 'اكتب رسالتك أولًا';

  @override
  String get feedbackFailed =>
      'لم تُرسل. رسالتك ما زالت هنا، يُرجى المحاولة من جديد.';

  @override
  String get feedbackNoInternet =>
      'تعذّر الاتصال، لذلك لم تُرسل. رسالتك ما زالت هنا.';

  @override
  String get feedbackTooSlow =>
      'استغرق الإرسال وقتًا طويلًا فأُوقف. رسالتك ما زالت هنا. يمكنك إرسالها من جديد، ولن تصل مرتين.';

  @override
  String get feedbackMaybeSent =>
      'ربما وصلتنا هذه الرسالة من قبل. لم نتمكن من التأكد، لذلك ما زالت هنا.';

  @override
  String get countryPk => 'باكستان';

  @override
  String get countryAe => 'الإمارات العربية المتحدة';

  @override
  String get countrySa => 'المملكة العربية السعودية';

  @override
  String get countryQa => 'قطر';

  @override
  String get countryKw => 'الكويت';

  @override
  String get countryOm => 'عُمان';

  @override
  String get countryBh => 'البحرين';

  @override
  String get countryGb => 'المملكة المتحدة';

  @override
  String get countryUs => 'الولايات المتحدة';

  @override
  String get countryCa => 'كندا';

  @override
  String get countryAu => 'أستراليا';

  @override
  String get countryDe => 'ألمانيا';

  @override
  String get countryFr => 'فرنسا';

  @override
  String get countryIt => 'إيطاليا';

  @override
  String get countryEs => 'إسبانيا';

  @override
  String get countryNl => 'هولندا';

  @override
  String get countryIe => 'أيرلندا';

  @override
  String get keypadDelete => 'حذف آخر رقم';

  @override
  String get backupAgain =>
      'أنشئ نسخة جديدة من حين لآخر، لتبقى السجلات الأحدث بأمان أيضًا.';

  @override
  String get holdFileTitle => 'اضغط مطولًا على الملف';

  @override
  String get holdFileBody =>
      'في هذا الهاتف، النقرة القصيرة تعرض محتوى الملف فقط. اضغط مطولًا على نسختك الاحتياطية حتى يتم تحديدها، ثم انقر على \"فتح\" في الأعلى.';

  @override
  String get aboutTitle => 'عن التطبيق';

  @override
  String aboutVersion(String version) {
    return 'الإصدار $version';
  }

  @override
  String get aboutPrivacy =>
      'تبقى سجلاتك على هاتفك، وفي Google Drive الخاص بك إذا فعّلت ذلك. لا يصلنا إلا الملاحظات التي تكتبها، وتقارير الأعطال وأعداد الاستخدام إذا كانت مفعّلة. تأتي الإعلانات في النسخة المجانية من Google.';

  @override
  String get aboutPolicy => 'سياسة الخصوصية';

  @override
  String get aboutPolicyBody => 'تُفتح في المتصفح';

  @override
  String get aboutSupport => 'راسلنا';

  @override
  String get aboutLicences => 'تراخيص الخطوط والبرامج مفتوحة المصدر';

  @override
  String get aboutLinkCopied => 'لم يتمكن أي تطبيق من فتحه، فنُسخ العنوان.';

  @override
  String get adLabel => 'إعلان';

  @override
  String get vehicleLimitOffer =>
      'شاهد إعلانًا قصيرًا لإضافة مركبة أخرى. مع Pro لا حدود ولا إعلانات. تبقى مركباتك الحالية كما هي.';

  @override
  String get actionWatchAd => 'مشاهدة إعلان';

  @override
  String get adLoading => 'جارٍ تحميل الإعلان…';

  @override
  String get adClosedEarly =>
      'أُغلق الإعلان قبل نهايته، لذلك لم تُفتح إضافة مركبة.';

  @override
  String get adNotAvailable =>
      'لا يوجد إعلان الآن، لذلك يمكنك إضافة هذه المركبة بدونه.';

  @override
  String get proTitle => 'باقة DriveSaathi Pro';

  @override
  String get proTagline => 'ادفع مرة واحدة. دون إعلانات أو رسوم شهرية.';

  @override
  String get proNoAds => 'لا إعلانات في التطبيق كله';

  @override
  String get proVehicles => 'أي عدد من المركبات تريده';

  @override
  String get proSupport => 'يساعدنا على الاستمرار في تطوير DriveSaathi';

  @override
  String get proStaysFree =>
      'تبقى السجلات والتقارير والتذكيرات والنسخ الاحتياطية مجانية للجميع.';

  @override
  String get proPayment => 'يتم الدفع عبر Google Play، ولا نرى بطاقتك أبدًا.';

  @override
  String actionBuyPro(String price) {
    return 'احصل على Pro مقابل $price';
  }

  @override
  String get actionGetPro => 'احصل على Pro';

  @override
  String get actionRestorePurchase => 'استعادة الشراء';

  @override
  String get proOwnedTitle => 'لديك Pro';

  @override
  String get proOwnedBody => 'شكرًا لك! لا إعلانات ولا حد لعدد المركبات.';

  @override
  String get proPending =>
      'لم تكتمل عملية الدفع بعد. سيبدأ Pro تلقائيًا فور استلام Google Play للمبلغ.';

  @override
  String get proUnavailable =>
      'لم يستجب Google Play، لذلك لا يتوفر السعر الآن. تحقق من الإنترنت وحاول من جديد.';

  @override
  String get proFailed => 'لم تكتمل عملية الشراء. يرجى المحاولة من جديد.';

  @override
  String get proNotFound => 'لم يُعثر على شراء Pro لحساب Google هذا.';

  @override
  String get proCheckFailed => 'لم يستجب Google Play. يرجى المحاولة لاحقًا.';

  @override
  String get proTestNote => 'نسخة تجريبية: لا يتم أي شراء أو دفع حقيقي.';

  @override
  String get actionTryAgain => 'حاول من جديد';

  @override
  String get settingsStatistics => 'مشاركة أعداد الاستخدام';

  @override
  String get settingsStatisticsBody =>
      'يعدّ خطوات مثل أول سجل أو نسخة احتياطية لنعرف ما يفيد. لا يشمل أبدًا مركباتك أو لوحاتها أو المبالغ أو الملاحظات.';

  @override
  String get settingsAdChoices => 'خيارات الإعلانات';

  @override
  String get settingsAdChoicesBody => 'غيّر ما وافقت عليه بشأن الإعلانات.';

  @override
  String get followCountryTitle => 'هل تريد تغيير العملة والوحدات أيضًا؟';

  @override
  String followCountryBody(String country, String units) {
    return 'المعتاد في $country: $units.';
  }

  @override
  String get actionKeepMine => 'الإبقاء على اختياري';

  @override
  String changeCurrencyTitle(String currency) {
    return 'هل تريد تغيير العملة إلى $currency؟';
  }

  @override
  String changeCurrencyBody(String currency) {
    return 'تبقى التكاليف المسجّلة سابقًا بعملتها. تحسب المجاميع والتقارير التكاليف بعملة $currency فقط.';
  }

  @override
  String get statTotalCost => 'إجمالي التكلفة';

  @override
  String get statAverageMileage => 'متوسط الاستهلاك';

  @override
  String fuelPriceSince(String date) {
    return 'منذ $date';
  }

  @override
  String firstEstimate(String amount) {
    return 'تقدير تقريبي: نحو $amount للوقود شهريًا';
  }

  @override
  String firstEstimateBasis(String distance, String mileage) {
    return 'على أساس $distance شهريًا و$mileage. تحل أرقامك الفعلية محله بعد تسجيل الوقود.';
  }

  @override
  String get batteryTipTitle => 'تأكد من وصول التنبيهات في وقتها';

  @override
  String get batteryTipBody =>
      'توقف هواتف مثل هاتفك التطبيقات لتوفير البطارية، فتتأخر التنبيهات. افتح البطارية في إعدادات التطبيق واسمح لتطبيق DriveSaathi بالعمل في الخلفية.';

  @override
  String get actionOpenSettings => 'فتح الإعدادات';

  @override
  String get driveTitle => 'النسخ الاحتياطي التلقائي';

  @override
  String get driveOffBody =>
      'يمكن لتطبيق DriveSaathi حفظ نسخة أسبوعيًا في Google Drive الخاص بك. توضع النسخة في مجلد مخفي لا يفتحه إلا هذا التطبيق، ولا يمكننا رؤيتها.';

  @override
  String get actionDriveOn => 'النسخ الاحتياطي إلى Google Drive';

  @override
  String get driveOn =>
      'مفعّل: نسخة جديدة كل أسبوع، وقبل ذلك بعد تغييرات كثيرة.';

  @override
  String driveAccount(String account) {
    return 'حساب Google: $account';
  }

  @override
  String driveLast(String date) {
    return 'آخر نسخة في Google Drive: $date';
  }

  @override
  String get driveNever => 'لا توجد نسخة في Google Drive بعد';

  @override
  String get actionDriveNow => 'النسخ الآن';

  @override
  String get actionTurnOff => 'إيقاف';

  @override
  String get driveOffAskTitle => 'هل تريد إيقاف النسخ الاحتياطي التلقائي؟';

  @override
  String get driveOffAskBody =>
      'يمكن إبقاء النسخ في Google Drive أو حذفها نهائيًا. لن تتغيّر السجلات على هذا الهاتف.';

  @override
  String get actionDriveOffKeep => 'إيقاف مع إبقاء النسخ';

  @override
  String get actionDriveOffDelete => 'إيقاف وحذف النسخ';

  @override
  String get driveSaved => 'حُفظت في Google Drive الخاص بك';

  @override
  String get driveTurnedOff => 'تم إيقاف النسخ الاحتياطي التلقائي';

  @override
  String get driveCopiesDeleted =>
      'تم إيقاف النسخ الاحتياطي التلقائي وحذف النسخ';

  @override
  String get driveNeedsPermission =>
      'يحتاج Google Drive إلى إذنك من جديد. لن تُنشأ نسخ جديدة حتى ذلك الحين.';

  @override
  String get driveWorking => 'جارٍ الاتصال مع Google Drive…';

  @override
  String get problemDriveInternet =>
      'تعذّر الوصول إلى Google Drive. تحقق من الإنترنت وحاول من جديد.';

  @override
  String get problemDrivePermission =>
      'ليس لدى DriveSaathi إذنك لاستخدام Google Drive.';

  @override
  String get problemDriveFull =>
      'مساحة التخزين في حساب Google ممتلئة. أفرغ بعضها وحاول من جديد.';

  @override
  String get problemDriveFailed =>
      'لم ينفّذ Google Drive الطلب. يرجى المحاولة لاحقًا.';

  @override
  String get driveFailedTitle => 'لم ينجح ذلك مع Google Drive';

  @override
  String get restoreDriveBody =>
      'إذا سبق أن حفظت نسخًا في Google Drive فاختر إحداها.';

  @override
  String get actionRestoreDrive => 'الاستعادة من Google Drive';

  @override
  String get driveCopiesTitle => 'اختر نسخة';

  @override
  String get driveNoCopiesTitle => 'لم يُعثر على نسخة';

  @override
  String get driveNoCopies =>
      'لا توجد نسخة من DriveSaathi في حساب Google هذا. ربما استخدمت حسابًا آخر.';

  @override
  String get restoreDoneDrive =>
      'عادت سجلاتك. النسخ الاحتياطي التلقائي إلى Google Drive مفعّل.';

  @override
  String get driveTestNote =>
      'نسخة تجريبية: تبقى هذه النسخ على هذا الهاتف ولا تُرسل إلى Google Drive.';

  @override
  String get devRemovePro => 'إزالة Pro التجريبي';
}
