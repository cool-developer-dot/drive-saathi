import 'package:drive_saathi/app/providers.dart';
import 'package:drive_saathi/app/routes.dart';
import 'package:drive_saathi/core/widgets/illustration.dart';
import 'package:drive_saathi/core/widgets/vehicle_switcher_pill.dart';
import 'package:drive_saathi/data/remote/remote_store.dart';
import 'package:drive_saathi/domain/enums.dart';
import 'package:drive_saathi/domain/preferences.dart';
import 'package:drive_saathi/domain/units.dart';
import 'package:drive_saathi/l10n/gen/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/app_pump.dart';
import '../helpers/fake_device.dart';
import '../helpers/fake_statistics.dart';

class _Prices implements RemoteSource {
  const _Prices(this.since);

  final String since;

  @override
  Future<Map<String, String>> fetch() async => {
    'fuel_prices':
        '{"PK": {"currency": "PKR", '
        '"petrol": {"price": 266.45, "since": "$since"}}}',
  };
}

void main() {
  late FakeStatistics statistics;
  late FakeDevice device;

  setUp(() {
    statistics = FakeStatistics();
    device = FakeDevice();
  });

  Future<void> pump(
    WidgetTester tester,
    AppPreferences prefs, {
    Seed seed = Seed.full,
    Size size = const Size(360, 2400),
    double textScale = 1,
    String? pricesSince,
    Map<String, String> settings = const {},
  }) => pumpAppWithData(
    tester,
    prefs,
    seed: seed,
    size: size,
    textScale: textScale,
    settings: {'nothing': '', ...settings},
    phoneMaker: device.maker,
    extra: [
      statisticsPlatformProvider.overrideWithValue(statistics),
      deviceChannelProvider.overrideWithValue(device),
      if (pricesSince != null)
        remoteSourceProvider.overrideWithValue(_Prices(pricesSince)),
    ],
  );

  ProviderContainer containerOf(WidgetTester tester) =>
      ProviderScope.containerOf(tester.element(find.byType(MaterialApp)));

  AppPreferences prefsNow(WidgetTester tester) =>
      containerOf(tester).read(preferencesProvider).value!;

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  for (final v in [goldenVariants[0], goldenVariants[2], goldenVariants[3]]) {
    final l = lookupAppLocalizations(Locale(v.language));

    group('country and units, ${v.language}', () {
      Future<void> open(WidgetTester tester, String field) async {
        await tap(tester, find.text(field));
      }

      testWidgets('a new country offers its currency and units', (
        tester,
      ) async {
        await pump(tester, v.preferences);
        final before = prefsNow(tester);
        await pushRoute(tester, AppRoutes.settings);
        await open(tester, l.fieldCountry);
        await tap(tester, find.text(l.countryGb));
        expect(find.text(l.followCountryTitle), findsOneWidget);
        await tap(tester, find.text(l.actionKeepMine));
        expect(prefsNow(tester).countryCode, 'GB');
        expect(prefsNow(tester).currencyCode, before.currencyCode);
        expect(prefsNow(tester).distanceUnit, before.distanceUnit);

        await open(tester, l.fieldCountry);
        await tap(tester, find.text(l.countryUs));
        await tap(tester, find.widgetWithText(FilledButton, l.actionChange));
        expect(prefsNow(tester).countryCode, 'US');
        expect(prefsNow(tester).currencyCode, 'USD');
        expect(prefsNow(tester).distanceUnit, DistanceUnit.mi);
        expect(prefsNow(tester).efficiencyUnit, EfficiencyUnit.mpgUs);
        // Kept for the next start.
        final stored = await containerOf(tester)
            .read(settingsStoreProvider)
            .readAll();
        expect(AppPreferences.fromMap(stored).currencyCode, 'USD');
      });

      testWidgets('another currency: says that old costs are not converted', (
        tester,
      ) async {
        await pump(tester, v.preferences);
        final before = prefsNow(tester).currencyCode;
        final next = before == 'EUR' ? 'GBP' : 'EUR';
        await pushRoute(tester, AppRoutes.settings);
        await open(tester, l.fieldCurrency);
        await tap(tester, find.text(next));
        expect(find.byType(AlertDialog), findsOneWidget);
        await tap(tester, find.text(l.actionCancel));
        expect(prefsNow(tester).currencyCode, before);

        await open(tester, l.fieldCurrency);
        await tap(tester, find.text(next));
        await tap(tester, find.widgetWithText(FilledButton, l.actionChange));
        expect(prefsNow(tester).currencyCode, next);
      });

      testWidgets('miles bring miles per gallon', (tester) async {
        await pump(tester, v.preferences);
        await pushRoute(tester, AppRoutes.settings);
        await open(tester, l.fieldDistanceUnit);
        await tap(tester, find.text(l.unitMiles));
        expect(prefsNow(tester).distanceUnit, DistanceUnit.mi);
        expect(
          UnitConversions.efficiencyUnitsFor(DistanceUnit.mi),
          contains(prefsNow(tester).efficiencyUnit),
        );
        await open(tester, l.fieldEfficiencyUnit);
        await tap(tester, find.byType(ListTile).last);
        expect(
          prefsNow(tester).efficiencyUnit,
          UnitConversions.efficiencyUnitsFor(DistanceUnit.mi).last,
        );
      });
    });

    testWidgets('fuel price and first estimate, ${v.language}', (tester) async {
      final prefs = v.preferences.copyWith(
        countryCode: 'PK',
        currencyCode: 'PKR',
      );
      await pump(
        tester,
        prefs,
        seed: Seed.vehicleOnly,
        pricesSince: '2026-12-16',
        size: const Size(360, 640),
        textScale: 1.3,
      );
      expect(
        find.textContaining(l.fuelPetrol, findRichText: true),
        findsWidgets,
      );
      final f = containerOf(tester).read(formattersProvider);
      // 1,250 km at 13 km/l, or what the vehicle type needs, at 266.45.
      expect(
        find.textContaining(f.digits('266.45'), findRichText: true),
        findsWidgets,
      );
      expect(
        find.byWidgetPredicate(
          (w) =>
              w is Text &&
              (w.data ?? '').startsWith(
                l.firstEstimate('|').split('|').first.trim(),
              ),
        ),
        findsWidgets,
      );
    });

    testWidgets('battery tip, ${v.language}', (tester) async {
      device = FakeDevice(maker: 'Xiaomi');
      await pump(
        tester,
        v.preferences,
        size: const Size(360, 640),
        textScale: 1.3,
      );
      await goRoute(tester, AppRoutes.reminders);
      expect(find.text(l.batteryTipTitle), findsOneWidget);
      await tap(tester, find.text(l.actionOpenSettings));
      expect(device.settingsOpened, 1);
      expect(find.text(l.batteryTipTitle), findsNothing);
      final stored = await containerOf(tester)
          .read(settingsStoreProvider)
          .readAll();
      expect(stored, containsPair('tip.battery', 'seen'));
    });
  }

  final en = goldenVariants[0];
  final l = lookupAppLocalizations(const Locale('en'));

  group('statistics', () {
    testWidgets('on in Pakistan, and the switch turns it off', (tester) async {
      await pump(tester, en.preferences.copyWith(countryCode: 'PK'));
      expect(statistics.calls, ['on']);
      await pushRoute(tester, AppRoutes.settings);
      await tap(tester, find.text(l.settingsStatistics));
      expect(statistics.calls, ['on', 'off']);
      await tap(tester, find.text(l.settingsStatistics));
      expect(statistics.calls, ['on', 'off', 'on']);
    });

    testWidgets('off in Germany until switched on', (tester) async {
      await pump(tester, en.preferences.copyWith(countryCode: 'DE'));
      expect(statistics.calls, isNot(contains('on')));
      await pushRoute(tester, AppRoutes.settings);
      final tile = tester.widget<SwitchListTile>(
        find.widgetWithText(SwitchListTile, l.settingsStatistics),
      );
      expect(tile.value, isFalse);
      await tap(tester, find.text(l.settingsStatistics));
      expect(statistics.calls.last, 'on');
    });
  });

  group('fuel price', () {
    testWidgets('not known: no chip and no estimate', (tester) async {
      await pump(tester, en.preferences, seed: Seed.vehicleOnly);
      expect(find.textContaining('since'), findsNothing);
    });

    testWidgets('a price in another currency is not shown', (tester) async {
      await pump(
        tester,
        en.preferences.copyWith(countryCode: 'PK', currencyCode: 'USD'),
        seed: Seed.vehicleOnly,
        pricesSince: '2026-12-16',
      );
      expect(find.textContaining('266.45', findRichText: true), findsNothing);
    });
  });

  testWidgets('no battery tip on phones that leave apps alone', (tester) async {
    device = FakeDevice(maker: 'samsung');
    await pump(tester, en.preferences);
    await goRoute(tester, AppRoutes.reminders);
    expect(find.text(l.batteryTipTitle), findsNothing);
  });

  group('swiping the vehicle pill', () {
    Future<String> swipe(WidgetTester tester, double dx) async {
      await tester.fling(find.byType(VehicleSwitcherPill), Offset(dx, 0), 1000);
      await tester.pumpAndSettle();
      return tester
          .widget<VehicleSwitcherPill>(find.byType(VehicleSwitcherPill))
          .name;
    }

    testWidgets('goes to the next one and round again', (tester) async {
      await pump(tester, en.preferences);
      final first = tester
          .widget<VehicleSwitcherPill>(find.byType(VehicleSwitcherPill))
          .name;
      final second = await swipe(tester, -100);
      expect(second, isNot(first));
      expect(await swipe(tester, 100), first);
      expect(await swipe(tester, -100), second);
      expect(await swipe(tester, -100), first);
    });

    testWidgets('a tap still opens the list', (tester) async {
      await pump(tester, en.preferences);
      await tester.tap(find.byType(VehicleSwitcherPill));
      await tester.pumpAndSettle();
      expect(find.text(l.actionManageVehicles), findsOneWidget);
    });
  });

  testWidgets('every vehicle type has its own drawing', (tester) async {
    final drawings = {
      for (final type in VehicleType.values) vehicleDrawing(type),
    };
    expect(drawings, hasLength(VehicleType.values.length));
  });
}
