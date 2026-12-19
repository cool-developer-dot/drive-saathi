import 'dart:ui' show Locale, PlatformDispatcher;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/format/app_formatters.dart';
import '../data/db/app_database.dart';
import '../data/repositories/expense_repository.dart';
import '../data/repositories/fuel_log_repository.dart';
import '../data/repositories/history_repository.dart';
import '../data/repositories/odometer_repository.dart';
import '../data/repositories/onboarding_service.dart';
import '../data/repositories/service_repository.dart';
import '../data/repositories/settings_store.dart';
import '../data/repositories/vehicle_repository.dart';
import '../domain/country/country_detector.dart';
import '../domain/country/country_profile.dart';
import '../domain/country/currency.dart';
import '../domain/enums.dart';
import '../domain/plan_limits.dart';
import '../domain/preferences.dart';
import '../platform/device_channel.dart';
import 'flavor.dart';

const supportedLanguageCodes = ['en', 'ur', 'ar'];

final appFlavorProvider = Provider<AppFlavor>((ref) => AppFlavor.prod);

final appDatabaseProvider = Provider<AppDatabase>(
  (ref) => throw UnimplementedError('Override appDatabaseProvider at startup'),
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
