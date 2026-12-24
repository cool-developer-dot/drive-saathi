import 'dart:convert';

import 'package:drift/drift.dart' show DatabaseConnection, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:drive_saathi/app/providers.dart';
import 'package:drive_saathi/data/db/app_database.dart';
import 'package:drive_saathi/data/repositories/settings_store.dart';
import 'package:drive_saathi/domain/country/country_detector.dart';
import 'package:drive_saathi/domain/enums.dart';
import 'package:drive_saathi/domain/preferences.dart';
import 'package:drive_saathi/platform/device_channel.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/misc.dart' show Override;

/// Fixed "now" so dates in screenshots never change.
final testNow = DateTime(2026, 12, 21, 10);

final testVehicle = Vehicle(
  id: 'vehicle-1',
  createdAt: DateTime.utc(2026, 12, 1),
  updatedAt: DateTime.utc(2026, 12, 1),
  name: 'Honda City',
  type: VehicleType.car,
  plate: 'LEA-1234',
  primaryFuel: FuelType.petrol,
  odometerM: 42000 * 1000,
  sortOrder: 0,
);

/// An empty database in memory. Streams close at once, so a test never
/// ends with a timer still pending.
AppDatabase testDatabase() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  return AppDatabase(
    DatabaseConnection(
      NativeDatabase.memory(),
      closeStreamsSynchronously: true,
    ),
  );
}

/// Overrides that run the whole app without a phone. Without [database]
/// the vehicle is the fixed [testVehicle] and logs go to an empty database;
/// with it, vehicles and logs come from that database.
List<Override> testOverrides({
  required AppPreferences preferences,
  SettingsStore? store,
  String simCountry = 'PK',
  RegionHints? regionHints,
  AppDatabase? database,
  String? phoneMaker,
  int androidApi = 36,
}) {
  return [
    appDatabaseProvider.overrideWithValue(database ?? testDatabase()),
    settingsStoreProvider.overrideWithValue(
      store ?? MemorySettingsStore(preferences.toMap()),
    ),
    clockProvider.overrideWithValue(() => testNow),
    deviceLocalesProvider.overrideWithValue(const [Locale('en', 'US')]),
    regionHintsProvider.overrideWith(
      (ref) async =>
          regionHints ??
          RegionHints(simCountry: simCountry, timeZone: 'Asia/Karachi'),
    ),
    deviceCapabilitiesProvider.overrideWith(
      (ref) async => DeviceCapabilities(
        totalRamBytes: 0,
        powerSaveMode: false,
        lowRamDevice: false,
        maker: phoneMaker,
        androidApi: androidApi,
      ),
    ),
    if (database == null) ...[
      activeVehicleProvider.overrideWith((ref) => Stream.value(testVehicle)),
      suggestedFuelPriceProvider.overrideWith((ref, fuel) async => 272890),
    ],
  ];
}

/// Loads the app's real fonts (and Material icons) so golden images show
/// actual Urdu and Arabic shaping instead of the test font's boxes.
Future<void> loadAppFonts() async {
  final manifest = json.decode(
    await rootBundle.loadString('FontManifest.json'),
  ) as List<dynamic>;
  for (final entry in manifest.cast<Map<String, dynamic>>()) {
    final loader = FontLoader(entry['family'] as String);
    for (final font
        in (entry['fonts'] as List<dynamic>).cast<Map<String, dynamic>>()) {
      loader.addFont(rootBundle.load(font['asset'] as String));
    }
    await loader.load();
  }
}
