import 'package:drift/drift.dart';

import '../../domain/enums.dart';
import '../../domain/preferences.dart';
import '../../domain/reminder_presets.dart';
import '../db/app_database.dart';
import 'settings_store.dart';

class OnboardingResult {
  const OnboardingResult({
    required this.preferences,
    required this.vehicleName,
    required this.vehicleType,
    required this.fuelType,
    required this.odometerM,
    required this.annualTax,
    required this.addSuggestedReminders,
    this.plate,
  });

  /// Language, region and units chosen in steps 1 and 2.
  final AppPreferences preferences;
  final String vehicleName;
  final VehicleType vehicleType;
  final FuelType fuelType;
  final int odometerM;
  final String? plate;
  final ReminderKind annualTax;
  final bool addSuggestedReminders;
}

/// Saves everything onboarding collects in one transaction, so a crash
/// half-way never leaves a vehicle without settings or the reverse.
class OnboardingService {
  OnboardingService(this._db, this._settings);

  final AppDatabase _db;
  final SettingsStore _settings;

  Future<AppPreferences> complete(OnboardingResult result) {
    return _db.transaction(() async {
      final vehicle = await _db
          .into(_db.vehicles)
          .insertReturning(
            VehiclesCompanion.insert(
              name: result.vehicleName,
              type: result.vehicleType,
              primaryFuel: result.fuelType,
              plate: Value(result.plate),
              odometerM: Value(result.odometerM),
            ),
          );

      if (result.addSuggestedReminders) {
        final presets = ReminderPresets.forVehicle(
          result.vehicleType,
          annualTax: result.annualTax,
        );
        await _db.batch((batch) {
          batch.insertAll(_db.reminders, [
            for (final preset in presets)
              RemindersCompanion.insert(
                vehicleId: vehicle.id,
                kind: preset.kind,
                repeatDays: Value(preset.repeatDays),
                repeatDistanceM: Value(preset.repeatDistanceM),
                dueOdometerM: Value(
                  preset.repeatDistanceM == null
                      ? null
                      : result.odometerM + preset.repeatDistanceM!,
                ),
              ),
          ]);
        });
      }

      final preferences = result.preferences.copyWith(
        onboardingDone: true,
        activeVehicleId: vehicle.id,
      );
      await _settings.writeAll(preferences.toMap());
      return preferences;
    });
  }
}
