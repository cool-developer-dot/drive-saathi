@Tags(['golden'])
library;

import 'dart:io';

import 'package:drive_saathi/app/providers.dart';
import 'package:drive_saathi/app/routes.dart';
import 'package:drive_saathi/data/drive/drive_storage.dart';
import 'package:drive_saathi/data/pro/pro_service.dart';
import 'package:drive_saathi/data/remote/remote_store.dart';
import 'package:drive_saathi/data/repositories/vehicle_repository.dart';
import 'package:drive_saathi/domain/enums.dart';
import 'package:drive_saathi/l10n/gen/app_localizations.dart';
import 'package:drive_saathi/platform/backup_platform.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/app_pump.dart';
import '../helpers/fake_ads.dart';
import '../helpers/test_harness.dart';

Future<void> _matchGolden(String name) => expectLater(
  find.byType(MaterialApp),
  matchesGoldenFile('goldens/$name.png'),
);

class _Prices implements RemoteSource {
  const _Prices(this.country, this.currency, this.price);

  final String country;
  final String currency;
  final num price;

  @override
  Future<Map<String, String>> fetch() async => {
    'fuel_prices':
        '{"$country": {"currency": "$currency", '
        '"petrol": {"price": $price, "since": "2026-12-16"}}}',
  };
}

void main() {
  setUpAll(loadAppFonts);

  late Directory root;
  late TestDriveStorage drive;
  late TestProStore store;
  setUp(() {
    root = Directory.systemTemp.createTempSync('week6_golden_test');
    drive = TestDriveStorage(Directory('${root.path}/drive'), isTest: false);
    store = TestProStore();
  });
  tearDown(() => root.deleteSync(recursive: true));

  for (final v in goldenVariants) {
    final l = lookupAppLocalizations(Locale(v.language));

    Future<void> pump(
      WidgetTester tester, {
      Seed seed = Seed.full,
      Size size = const Size(360, 800),
      String? phoneMaker,
      RemoteSource? prices,
    }) => pumpAppWithData(
      tester,
      v.preferences,
      seed: seed,
      size: size,
      savedSettings: true,
      phoneMaker: phoneMaker,
      extra: [
        backupPlatformProvider.overrideWithValue(FakeBackupPlatform(root)),
        driveStorageProvider.overrideWithValue(drive),
        offersDriveProvider.overrideWithValue(true),
        adsPlatformProvider.overrideWithValue(FakeAds()),
        adsSetUpProvider.overrideWithValue(true),
        proStoreProvider.overrideWithValue(store),
        if (prices != null) remoteSourceProvider.overrideWithValue(prices),
      ],
    );

    testWidgets('Pro, offered and owned, ${v.name}', (tester) async {
      await pump(tester);
      await pushRoute(tester, AppRoutes.pro);
      await _matchGolden('pro_offer_${v.name}');
      store.happen(ProEvent.bought);
      await tester.pumpAndSettle();
      await _matchGolden('pro_owned_${v.name}');
    });

    testWidgets('past the free vehicles, ${v.name}', (tester) async {
      await pump(tester, seed: Seed.vehicleOnly);
      final container = ProviderScope.containerOf(
        tester.element(find.byType(MaterialApp)),
      );
      final vehicles = container.read(vehicleRepositoryProvider);
      for (final name in ['Suzuki Alto', 'Honda CD70']) {
        await tester.runAsync(
          () => vehicles.add(
            VehicleInput(
              name: name,
              type: name == 'Honda CD70' ? VehicleType.bike : VehicleType.car,
              primaryFuel: FuelType.petrol,
            ),
            odometerM: 1000000,
          ),
        );
      }
      await tester.pumpAndSettle();
      await pushRoute(tester, AppRoutes.vehicles);
      await _matchGolden('vehicles_three_${v.name}');
      await tester.tap(find.text(l.actionAddVehicle));
      await tester.pumpAndSettle();
      await _matchGolden('vehicle_limit_${v.name}');
    });

    testWidgets('automatic backup, ${v.name}', (tester) async {
      await pump(tester, size: const Size(360, 1300));
      await pushRoute(tester, AppRoutes.backup);
      await _matchGolden('drive_off_${v.name}');
      await tester.tap(find.text(l.actionDriveOn));
      await pumpUntilFound(tester, find.text(l.driveOn));
      ScaffoldMessenger.of(tester.element(find.text(l.driveOn)))
          .removeCurrentSnackBar();
      await tester.pumpAndSettle();
      await _matchGolden('drive_on_${v.name}');
    });

    testWidgets('first day with a known fuel price, ${v.name}', (tester) async {
      await pump(
        tester,
        seed: Seed.vehicleOnly,
        prices: switch (v.preferences.countryCode) {
          'AE' => const _Prices('AE', 'AED', 2.62),
          'GB' => const _Prices('GB', 'GBP', 1.36),
          _ => const _Prices('PK', 'PKR', 266.45),
        },
      );
      await _matchGolden('dashboard_first_${v.name}');
    });

    testWidgets('history with an ad, ${v.name}', (tester) async {
      await pump(tester, size: const Size(360, 1300));
      await goRoute(tester, AppRoutes.history);
      await _matchGolden('history_ad_${v.name}');
    });

    testWidgets('battery tip, ${v.name}', (tester) async {
      await pump(tester, phoneMaker: 'Xiaomi');
      await goRoute(tester, AppRoutes.reminders);
      await _matchGolden('battery_tip_${v.name}');
    });

    testWidgets('all settings, ${v.name}', (tester) async {
      await pump(tester, size: const Size(360, 1900));
      await pushRoute(tester, AppRoutes.settings);
      await _matchGolden('settings_all_${v.name}');
    });
  }
}
