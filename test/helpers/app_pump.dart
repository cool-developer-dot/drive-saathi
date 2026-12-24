import 'package:drive_saathi/app/app.dart';
import 'package:drive_saathi/data/db/app_database.dart';
import 'package:drive_saathi/data/repositories/settings_store.dart';
import 'package:drive_saathi/domain/country/country_detector.dart';
import 'package:drive_saathi/domain/enums.dart';
import 'package:drive_saathi/domain/preferences.dart';
import 'package:drive_saathi/domain/units.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'sample_data.dart';
import 'test_harness.dart';

/// One look of the app: language, region and theme.
class Variant {
  const Variant(this.name, this.preferences);

  final String name;
  final AppPreferences preferences;

  String get language => preferences.languageCode!;
  String get currency => preferences.currencyCode!;
}

/// The four looks every screen's golden image is taken in.
const goldenVariants = [
  Variant(
    'en_light',
    AppPreferences(
      languageCode: 'en',
      countryCode: 'PK',
      currencyCode: 'PKR',
      themeMode: ThemeMode.light,
    ),
  ),
  Variant(
    'en_dark',
    AppPreferences(
      languageCode: 'en',
      countryCode: 'GB',
      currencyCode: 'GBP',
      distanceUnit: DistanceUnit.mi,
      efficiencyUnit: EfficiencyUnit.mpgUk,
      themeMode: ThemeMode.dark,
    ),
  ),
  Variant(
    'ur_dark',
    AppPreferences(
      languageCode: 'ur',
      countryCode: 'PK',
      currencyCode: 'PKR',
      themeMode: ThemeMode.dark,
    ),
  ),
  Variant(
    'ar_light',
    AppPreferences(
      languageCode: 'ar',
      countryCode: 'AE',
      currencyCode: 'AED',
      digitStyle: DigitStyle.arabicIndic,
      themeMode: ThemeMode.light,
    ),
  ),
];

/// What the database holds when the app starts.
enum Seed {
  /// No vehicles at all.
  none,

  /// One vehicle, nothing logged.
  vehicleOnly,

  /// Two vehicles and every kind of log.
  logs,

  /// [logs] plus reminders in every state.
  full,
}

/// Starts the whole app on a real in-memory database, past onboarding.
/// [size] is in dp; the default is a 360 × 800 phone. With [savedSettings]
/// the settings are in the database too, as on a phone, so that a restore
/// can replace them. [fill] adds data of its own on top of [seed], and
/// [settings] are stored beside the preferences. [phoneMaker] is the
/// phone's brand.
Future<AppDatabase> pumpAppWithData(
  WidgetTester tester,
  AppPreferences preferences, {
  Seed seed = Seed.logs,
  Size size = const Size(360, 800),
  double textScale = 1,
  RegionHints? regionHints,
  List<Override> extra = const [],
  bool savedSettings = false,
  bool onboardingDone = true,
  Future<void> Function(AppDatabase db)? fill,
  Map<String, String> settings = const {},
  String? phoneMaker,
  int androidApi = 36,
}) async {
  tester.view.physicalSize = size * 2;
  tester.view.devicePixelRatio = 2;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  // The caret blinks forever; reduce motion stops it so frames settle.
  tester.platformDispatcher.accessibilityFeaturesTestValue =
      const FakeAccessibilityFeatures(disableAnimations: true);
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);

  final db = testDatabase();
  await tester.runAsync(() async {
    switch (seed) {
      case Seed.none:
        break;
      case Seed.vehicleOnly:
        await addVehicle(
          db,
          id: cityId,
          name: 'Honda City',
          type: VehicleType.car,
          fuel: FuelType.petrol,
          plate: 'LEA-1234',
          odometerKm: 42000,
          createdAt: DateTime.utc(2026, 12, 1, 12),
        );
      case Seed.logs:
        await seedSampleLogs(db, currency: preferences.currencyCode ?? 'PKR');
      case Seed.full:
        await seedSampleLogs(db, currency: preferences.currencyCode ?? 'PKR');
        await seedReminders(db);
    }
    await fill?.call(db);
  });

  final saved = preferences.copyWith(
    onboardingDone: onboardingDone,
    activeVehicleId: seed == Seed.none ? null : cityId,
  );
  SettingsStore? store = settings.isEmpty
      ? null
      : MemorySettingsStore({...saved.toMap(), ...settings});
  if (savedSettings) {
    store = DriftSettingsStore(db);
    await tester.runAsync(() => store!.writeAll(saved.toMap()));
  }

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        ...testOverrides(
          preferences: saved,
          store: store,
          regionHints: regionHints,
          database: db,
          phoneMaker: phoneMaker,
          androidApi: androidApi,
        ),
        ...extra,
      ],
      child: const DriveSaathiApp(),
    ),
  );
  await tester.pumpAndSettle();
  return db;
}

/// Opens [location] on top of the current screen.
Future<void> pushRoute(WidgetTester tester, String location) async {
  GoRouter.of(tester.element(find.byType(Navigator).first)).push(location);
  await tester.pumpAndSettle();
}

/// Switches to a bottom-navigation tab.
Future<void> goRoute(WidgetTester tester, String location) async {
  GoRouter.of(tester.element(find.byType(Navigator).first)).go(location);
  await tester.pumpAndSettle();
}

/// Waits for real work, such as files and other threads, that a widget
/// test's own clock does not drive.
Future<void> pumpUntil(WidgetTester tester, bool Function() done) async {
  for (var i = 0; i < 400 && !done(); i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 10)),
    );
    await tester.pump(const Duration(milliseconds: 10));
  }
  expect(done(), isTrue, reason: 'waited 4 seconds');
  await tester.pumpAndSettle();
}

Future<void> pumpUntilFound(WidgetTester tester, Finder finder) =>
    pumpUntil(tester, () => finder.evaluate().isNotEmpty);
