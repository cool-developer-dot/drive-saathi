import 'dart:ui' show Locale, PlatformDispatcher;

import 'package:flutter/widgets.dart' show GlobalKey, NavigatorState;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../background/reminder_check.dart';
import '../core/format/app_formatters.dart';
import '../data/alerts/alert_service.dart';
import '../data/backup/backup_service.dart';
import '../data/crash/crash_reports.dart';
import '../data/db/app_database.dart';
import '../data/feedback/feedback_sender.dart';
import '../data/repositories/expense_repository.dart';
import '../data/repositories/fuel_log_repository.dart';
import '../data/repositories/history_repository.dart';
import '../data/repositories/ledger_repository.dart';
import '../data/repositories/odometer_repository.dart';
import '../data/repositories/onboarding_service.dart';
import '../data/repositories/reminder_repository.dart';
import '../data/repositories/service_repository.dart';
import '../data/repositories/settings_store.dart';
import '../data/repositories/vehicle_repository.dart';
import '../domain/alert_planner.dart';
import '../domain/country/country_detector.dart';
import '../domain/country/country_profile.dart';
import '../domain/country/currency.dart';
import '../domain/enums.dart';
import '../domain/local_calendar.dart';
import '../domain/numbers.dart';
import '../domain/plan_limits.dart';
import '../domain/preferences.dart';
import '../domain/reminders.dart';
import '../platform/alerts_platform.dart';
import '../platform/backup_platform.dart';
import '../platform/device_channel.dart';
import 'app_version.dart';
import 'flavor.dart';

const supportedLanguageCodes = ['en', 'ur', 'ar'];

/// The version as people see it. Fixed in screenshot tests, so that a new
/// build number does not change them.
final shownVersionProvider = Provider<String>((ref) => shownVersion);

final appFlavorProvider = Provider<AppFlavor>((ref) => AppFlavor.prod);

final appDatabaseProvider = Provider<AppDatabase>(
  (ref) => throw UnimplementedError('Override appDatabaseProvider at startup'),
);

/// The app's outermost navigator, for sheets that belong to no screen, such
/// as a backup opened from another app.
final rootNavigatorKeyProvider = Provider<GlobalKey<NavigatorState>>(
  (ref) => GlobalKey<NavigatorState>(),
);

/// Injectable clock so tests and golden images are stable.
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

final deviceChannelProvider = Provider<DeviceChannel>(
  (ref) => const DeviceChannel(),
);

final deviceLocalesProvider = Provider<List<Locale>>(
  (ref) => PlatformDispatcher.instance.locales,
);

final regionHintsProvider = FutureProvider<RegionHints>(
  (ref) => ref.watch(deviceChannelProvider).regionHints(),
);

final deviceCapabilitiesProvider = FutureProvider<DeviceCapabilities>(
  (ref) => ref.watch(deviceChannelProvider).capabilities(),
);

// Repositories ---------------------------------------------------------------

final settingsStoreProvider = Provider<SettingsStore>(
  (ref) => DriftSettingsStore(ref.watch(appDatabaseProvider)),
);

final vehicleRepositoryProvider = Provider<VehicleRepository>(
  (ref) => VehicleRepository(ref.watch(appDatabaseProvider)),
);

final fuelLogRepositoryProvider = Provider<FuelLogRepository>(
  (ref) => FuelLogRepository(
    ref.watch(appDatabaseProvider),
    ref.watch(vehicleRepositoryProvider),
  ),
);

final expenseRepositoryProvider = Provider<ExpenseRepository>(
  (ref) => ExpenseRepository(
    ref.watch(appDatabaseProvider),
    ref.watch(vehicleRepositoryProvider),
  ),
);

final serviceRepositoryProvider = Provider<ServiceRepository>(
  (ref) => ServiceRepository(
    ref.watch(appDatabaseProvider),
    ref.watch(vehicleRepositoryProvider),
  ),
);

final odometerRepositoryProvider = Provider<OdometerRepository>(
  (ref) => OdometerRepository(
    ref.watch(appDatabaseProvider),
    ref.watch(vehicleRepositoryProvider),
  ),
);

final onboardingServiceProvider = Provider<OnboardingService>(
  (ref) => OnboardingService(
    ref.watch(appDatabaseProvider),
    ref.watch(settingsStoreProvider),
    ref.watch(vehicleRepositoryProvider),
  ),
);

// Preferences ------------------------------------------------------------------

final preferencesProvider =
    AsyncNotifierProvider<PreferencesController, AppPreferences>(
      PreferencesController.new,
    );

class PreferencesController extends AsyncNotifier<AppPreferences> {
  @override
  Future<AppPreferences> build() async {
    final values = await ref.read(settingsStoreProvider).readAll();
    return AppPreferences.fromMap(values);
  }

  Future<void> change(AppPreferences Function(AppPreferences) update) async {
    final next = update(await future);
    state = AsyncData(next);
    await ref.read(settingsStoreProvider).writeAll(next.toMap());
  }

  /// Reads everything again, after a restore changed what is stored.
  Future<void> reload() async {
    final values = await ref.read(settingsStoreProvider).readAll();
    state = AsyncData(AppPreferences.fromMap(values));
  }

  Future<void> completeOnboarding(OnboardingResult result) async {
    final saved = await ref.read(onboardingServiceProvider).complete(result);
    state = AsyncData(saved);
  }
}

AppPreferences? _loaded(AsyncValue<AppPreferences> value) => switch (value) {
  AsyncData(:final value) => value,
  _ => null,
};

/// The language the UI is shown in: the user's choice, else the first
/// supported phone language, else English.
final effectiveLanguageProvider = Provider<String>((ref) {
  final chosen = _loaded(ref.watch(preferencesProvider))?.languageCode;
  if (chosen != null && supportedLanguageCodes.contains(chosen)) return chosen;
  for (final locale in ref.watch(deviceLocalesProvider)) {
    if (supportedLanguageCodes.contains(locale.languageCode)) {
      return locale.languageCode;
    }
  }
  return 'en';
});

/// Whether frosted glass is drawn, per the design's fallback rules.
final glassEnabledProvider = Provider<bool>((ref) {
  final prefs = _loaded(ref.watch(preferencesProvider));
  if (prefs?.reduceTransparency ?? false) return false;
  return switch (ref.watch(deviceCapabilitiesProvider)) {
    AsyncData(:final value) => value.canAffordGlass,
    _ => false,
  };
});

/// The driver's country, for names and choices that differ by country.
final countryProfileProvider = Provider<CountryProfile>((ref) {
  final code = _loaded(ref.watch(preferencesProvider))?.countryCode;
  return CountryProfile.byCode(code) ?? CountryProfile.fallback;
});

/// How many vehicles may be added, or null for no limit. Tests override it.
final vehicleLimitProvider = Provider<int?>((ref) => PlanLimits.vehicleLimit);

final formattersProvider = Provider<AppFormatters>((ref) {
  final prefs =
      _loaded(ref.watch(preferencesProvider)) ?? const AppPreferences();
  return AppFormatters(
    languageCode: ref.watch(effectiveLanguageProvider),
    currency: CurrencyInfo.of(prefs.currencyCode),
    distanceUnit: prefs.distanceUnit,
    efficiencyUnit: prefs.efficiencyUnit,
    digitStyle: prefs.digitStyle,
  );
});

// Vehicles and logs -------------------------------------------------------------

/// The vehicle the dashboard shows: the chosen one, else the first.
final activeVehicleProvider = StreamProvider<Vehicle?>((ref) {
  final activeId = _loaded(ref.watch(preferencesProvider))?.activeVehicleId;
  return ref
      .watch(vehicleRepositoryProvider)
      .watchActive()
      .map(
        (vehicles) =>
            vehicles.where((v) => v.id == activeId).firstOrNull ??
            vehicles.firstOrNull,
      );
});

/// Every live vehicle, in the order the driver sees them.
final vehiclesProvider = StreamProvider<List<Vehicle>>(
  (ref) => ref.watch(vehicleRepositoryProvider).watchActive(),
);

final historyRepositoryProvider = Provider<HistoryRepository>(
  (ref) => HistoryRepository(ref.watch(appDatabaseProvider)),
);

/// Every log of every vehicle, newest first, kept up to date.
final historyProvider = StreamProvider<HistoryData>(
  (ref) => ref.watch(historyRepositoryProvider).watchAll(),
);

final lastFuelPriceProvider = FutureProvider.family<int?, FuelType>(
  (ref, fuelType) =>
      ref.watch(fuelLogRepositoryProvider).lastUnitPriceMilli(fuelType),
);

// Numbers --------------------------------------------------------------------

/// How UTC times map to the driver's months and days. Tests override it.
final localCalendarProvider = Provider<LocalCalendar>(
  (ref) => const DeviceCalendar(),
);

final ledgerRepositoryProvider = Provider<LedgerRepository>(
  (ref) => LedgerRepository(ref.watch(appDatabaseProvider)),
);

/// Every cost, fill-up and odometer reading, kept up to date.
final ledgerProvider = StreamProvider<Ledger>(
  (ref) => ref.watch(ledgerRepositoryProvider).watch(),
);

/// The only source of totals, cost per km and mileage for the dashboard
/// and Reports, worked out from the logs in the current currency.
final numbersProvider = Provider<AsyncValue<Numbers>>((ref) {
  final currency = ref.watch(formattersProvider).currency.code;
  final calendar = ref.watch(localCalendarProvider);
  return ref
      .watch(ledgerProvider)
      .whenData(
        (ledger) => Numbers(ledger, currency: currency, calendar: calendar),
      );
});

// Reminders ------------------------------------------------------------------

final reminderRepositoryProvider = Provider<ReminderRepository>(
  (ref) => ReminderRepository(ref.watch(appDatabaseProvider)),
);

final remindersProvider = StreamProvider<List<Reminder>>(
  (ref) => ref.watch(reminderRepositoryProvider).watchAll(),
);

/// A reminder with its vehicle and where it stands today.
class ReminderView {
  const ReminderView({
    required this.row,
    required this.status,
    required this.vehicle,
  });

  final Reminder row;
  final ReminderStatus status;
  final Vehicle vehicle;

  ReminderInfo get info => row.info;
}

/// Every reminder of a live vehicle, most urgent first.
final reminderViewsProvider = Provider<AsyncValue<List<ReminderView>>>((ref) {
  final reminders = ref.watch(remindersProvider);
  final vehicles = ref.watch(vehiclesProvider);
  final numbers = ref.watch(numbersProvider).value;
  final now = ref.watch(clockProvider)();
  if (reminders is AsyncError) {
    return AsyncError(reminders.error!, reminders.stackTrace!);
  }
  if (vehicles is AsyncError) {
    return AsyncError(vehicles.error!, vehicles.stackTrace!);
  }
  final rows = reminders.value;
  final cars = vehicles.value;
  if (rows == null || cars == null) return const AsyncLoading();
  final byId = {for (final v in cars) v.id: v};
  final today = ReminderRules.day(now);
  final views = <ReminderView>[];
  for (final row in rows) {
    final vehicle = byId[row.vehicleId];
    if (vehicle == null) continue;
    final status = ReminderRules.statusOf(
      row.info,
      today: today,
      odometerM: vehicle.odometerM > 0 ? vehicle.odometerM : null,
      dailyM: numbers?.dailyDistanceM(vehicle.id, now.toUtc()),
    );
    views.add(ReminderView(row: row, status: status, vehicle: vehicle));
  }
  views.sort(
    (a, b) => ReminderRules.compare((a.info, a.status), (b.info, b.status)),
  );
  return AsyncData(views);
});

// Alerts ---------------------------------------------------------------------

/// The phone's notifications. Start-up swaps in the real plugin; tests keep
/// this in-memory one.
final alertsPlatformProvider = Provider<AlertsPlatform>((ref) => FakeAlerts());

/// The daily background check. Start-up swaps in WorkManager.
final backgroundWorkProvider = Provider<BackgroundWork>(
  (ref) => const NoBackgroundWork(),
);

final alertServiceProvider = Provider<AlertService>(
  (ref) => AlertService(
    db: ref.watch(appDatabaseProvider),
    settings: ref.watch(settingsStoreProvider),
    platform: ref.watch(alertsPlatformProvider),
    calendar: ref.watch(localCalendarProvider),
    clock: ref.watch(clockProvider),
    deviceLocales: () => ref.read(deviceLocalesProvider),
  ),
);

/// Whether the phone lets the app show alerts. Checked again on resume.
final alertsEnabledProvider = AsyncNotifierProvider<AlertsEnabled, bool>(
  AlertsEnabled.new,
);

class AlertsEnabled extends AsyncNotifier<bool> {
  @override
  Future<bool> build() => ref.watch(alertsPlatformProvider).areEnabled();

  Future<void> refresh() async {
    final enabled = await ref.read(alertsPlatformProvider).areEnabled();
    if (state.value != enabled) state = AsyncData(enabled);
  }
}

/// Dev builds: the alert time set for testing, else 9:00.
final devAlertTimeProvider = FutureProvider<AlertTime>((ref) async {
  final values = await ref.watch(settingsStoreProvider).readAll();
  return AlertTime.tryParse(values[AlertKeys.devAlertTime]) ??
      AlertTime.standard;
});

// Backup ---------------------------------------------------------------------

/// The share sheet and file picker. Start-up swaps in Android's.
final backupPlatformProvider = Provider<BackupPlatform>(
  (ref) => FakeBackupPlatform(),
);

final backupServiceProvider = Provider<BackupService>(
  (ref) => BackupService(
    db: ref.watch(appDatabaseProvider),
    folders: ref.watch(backupPlatformProvider).folders,
    clock: ref.watch(clockProvider),
  ),
);

/// When a backup last left the app, and the restore that can be undone.
typedef BackupStatus = ({DateTime? lastBackup, UndoableRestore? undoable});

final backupStatusProvider = FutureProvider<BackupStatus>((ref) async {
  final service = ref.watch(backupServiceProvider);
  return (
    lastBackup: await service.lastBackup(),
    undoable: await service.undoable(),
  );
});

// Feedback -------------------------------------------------------------------

/// Start-up swaps in the real one; tests keep this in-memory one.
final feedbackSenderProvider = Provider<FeedbackSender>(
  (ref) => TestFeedbackSender(),
);

// Crash reports --------------------------------------------------------------

/// Start-up swaps in the real one, which already listens for errors.
final crashReportsProvider = Provider<CrashReports>(
  (ref) => CrashReports(
    platform: const NoCrashPlatform(),
    settings: ref.watch(settingsStoreProvider),
  ),
);

/// The switch in Settings.
final crashReportsOnProvider = AsyncNotifierProvider<CrashReportsOn, bool>(
  CrashReportsOn.new,
);

class CrashReportsOn extends AsyncNotifier<bool> {
  @override
  Future<bool> build() => ref.watch(crashReportsProvider).isOn();

  Future<void> change(bool value) async {
    state = AsyncData(value);
    await ref.read(crashReportsProvider).setOn(value);
  }
}
