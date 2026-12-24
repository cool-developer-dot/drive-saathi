import 'package:drive_saathi/app/providers.dart';
import 'package:drive_saathi/app/routes.dart';
import 'package:drive_saathi/data/ads/ads_platform.dart';
import 'package:drive_saathi/data/pro/pro_service.dart';
import 'package:drive_saathi/data/remote/remote_store.dart';
import 'package:drive_saathi/domain/enums.dart';
import 'package:drive_saathi/features/dashboard/dashboard_screen.dart';
import 'package:drive_saathi/l10n/gen/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/app_pump.dart';
import '../helpers/fake_ads.dart';
import '../helpers/sample_data.dart';

class _Remote implements RemoteSource {
  const _Remote(this.ads);

  final String ads;

  @override
  Future<Map<String, String>> fetch() async => {'ads': ads};
}

void main() {
  late FakeAds ads;
  late TestProStore store;

  setUp(() {
    ads = FakeAds();
    store = TestProStore();
  });

  ProviderContainer containerOf(WidgetTester tester) =>
      ProviderScope.containerOf(tester.element(find.byType(MaterialApp)));

  Future<void> pump(
    WidgetTester tester,
    Variant v, {
    int vehicles = 2,
    Size size = const Size(360, 1200),
    double textScale = 1,
    bool setUp = true,
    String? remoteAds,
    int androidApi = 36,
    Map<String, String> settings = const {},
  }) async {
    await pumpAppWithData(
      tester,
      v.preferences,
      size: size,
      textScale: textScale,
      androidApi: androidApi,
      extra: [
        adsPlatformProvider.overrideWithValue(ads),
        proStoreProvider.overrideWithValue(store),
        adsSetUpProvider.overrideWithValue(setUp),
        if (remoteAds != null)
          remoteSourceProvider.overrideWithValue(_Remote(remoteAds)),
      ],
      settings: settings,
      fill: (db) async {
        for (var i = 2; i < vehicles; i++) {
          await addVehicle(
            db,
            id: 'extra-$i',
            name: 'Suzuki $i',
            type: VehicleType.car,
            fuel: FuelType.petrol,
            odometerKm: 1000,
            createdAt: DateTime.utc(2026, 12, 2 + i),
          );
        }
      },
    );
  }

  Future<void> tapText(WidgetTester tester, String text) async {
    // On a small phone the lower part of a page is not built yet.
    if (find.text(text).evaluate().isEmpty) {
      await tester.scrollUntilVisible(
        find.text(text),
        120,
        scrollable: find.byType(Scrollable).hitTestable().first,
      );
    }
    await tester.ensureVisible(find.text(text).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text(text).last);
    await tester.pumpAndSettle();
  }

  Future<void> goBack(WidgetTester tester) async {
    await tester.tap(find.byType(BackButton).last);
    await tester.pumpAndSettle();
  }

  Future<Map<String, String>> stored(WidgetTester tester) =>
      containerOf(tester).read(settingsStoreProvider).readAll();

  final en = goldenVariants[0];
  final l = lookupAppLocalizations(const Locale('en'));

  group('banners', () {
    testWidgets('consent comes first, then ads, then one banner', (
      tester,
    ) async {
      await pump(tester, en);
      await tester.scrollUntilVisible(
        find.text(l.adLabel),
        300,
        scrollable: find
            .descendant(
              of: find.byType(DashboardScreen),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      expect(ads.calls, ['consent', 'start', 'banner 320']);
      expect(ads.openBanners, 1);
    });

    testWidgets('one at the end of vehicles and reminders, one in history', (
      tester,
    ) async {
      await pump(tester, en, size: const Size(360, 1800));
      for (final (route, push) in [
        (AppRoutes.history, false),
        (AppRoutes.reminders, false),
        (AppRoutes.vehicles, true),
      ]) {
        await (push ? pushRoute : goRoute)(tester, route);
        // No reminders in this data, so no ad beside the empty page.
        expect(
          find.text(l.adLabel).hitTestable(),
          route == AppRoutes.reminders ? findsNothing : findsOneWidget,
          reason: route,
        );
      }
      // The report is only about the driver's numbers.
      expect(ads.openBanners, 3);
    });

    testWidgets('no consent, no internet or no ad: no trace of one', (
      tester,
    ) async {
      ads.consent = AdsConsent.no;
      await pump(tester, en, size: const Size(360, 1800));
      expect(ads.calls, ['consent']);
      expect(find.text(l.adLabel), findsNothing);
    });

    testWidgets('a new ad in the same place gets the room it needs', (
      tester,
    ) async {
      await pump(tester, en);
      await tester.scrollUntilVisible(
        find.text(l.adLabel),
        300,
        scrollable: find
            .descendant(
              of: find.byType(DashboardScreen),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      Size shown() => tester.getSize(
        find
            .ancestor(
              of: find.byIcon(Icons.image),
              matching: find.byType(SizedBox),
            )
            .first,
      );
      expect(shown().height, 60);
      ads.last!.size.value = Size(shown().width, 90);
      await tester.pump();
      expect(shown().height, 90);
    });
    testWidgets('no ad to show leaves no empty box', (tester) async {
      ads.hasBanner = false;
      await pump(tester, en, size: const Size(360, 1800));
      expect(ads.calls, contains('banner 320'));
      expect(find.text(l.adLabel), findsNothing);
    });

    testWidgets('with Pro nobody is asked, and nothing starts', (tester) async {
      store.owned = true;
      await pump(tester, en, size: const Size(360, 1800));
      expect(ads.calls, isEmpty);
      expect(find.text(l.adLabel), findsNothing);
    });

    testWidgets('a build without ad ids has no ads and no limit', (
      tester,
    ) async {
      await pump(tester, en, setUp: false, size: const Size(360, 1800));
      expect(ads.calls, isEmpty);
      final container = containerOf(tester);
      expect(container.read(vehicleLimitProvider), isNull);
      await pushRoute(tester, AppRoutes.settings);
      expect(find.text(l.proTitle), findsNothing);
    });

    testWidgets('a place can be switched off from the internet', (
      tester,
    ) async {
      await pump(
        tester,
        en,
        size: const Size(360, 1800),
        remoteAds: '{"dashboard": false, "free_vehicles": 5}',
      );
      expect(find.text(l.adLabel), findsNothing);
      expect(containerOf(tester).read(vehicleLimitProvider), 5);
      await goRoute(tester, AppRoutes.history);
      expect(find.text(l.adLabel), findsOneWidget);
    });

    testWidgets('Android 9 cannot draw banners, so there is none', (
      tester,
    ) async {
      await pump(tester, en, vehicles: 3, androidApi: 28);
      for (final route in [AppRoutes.history, AppRoutes.home]) {
        await goRoute(tester, route);
        expect(find.text(l.adLabel), findsNothing);
      }
      // Videos do play there, so the vehicle limit works as anywhere.
      expect(ads.calls, ['consent', 'start']);
      expect(containerOf(tester).read(vehicleLimitProvider), 3);
    });

    testWidgets('buying Pro takes the banner away at once', (tester) async {
      await pump(tester, en, size: const Size(360, 1800));
      expect(find.text(l.adLabel), findsOneWidget);
      store.happen(ProEvent.bought);
      await tester.pumpAndSettle();
      expect(find.text(l.adLabel), findsNothing);
      expect(ads.openBanners, 0);
    });

    testWidgets('ad choices in Settings only where the law asks for them', (
      tester,
    ) async {
      await pump(tester, en, size: const Size(360, 2400));
      await pushRoute(tester, AppRoutes.settings);
      expect(find.text(l.settingsAdChoices), findsNothing);
    });

    testWidgets('ad choices open the form again', (tester) async {
      ads.consent = const AdsConsent(canRequestAds: true, canChange: true);
      await pump(tester, en, size: const Size(360, 2400));
      await pushRoute(tester, AppRoutes.settings);
      ads.consent = const AdsConsent(canRequestAds: false, canChange: true);
      await tapText(tester, l.settingsAdChoices);
      expect(ads.calls.last, 'change');
      // The driver said no: the banner under this page is gone.
      expect(ads.openBanners, 0);
      expect(find.text(l.settingsAdChoices), findsOneWidget);
    });
  });

  for (final v in [goldenVariants[0], goldenVariants[2], goldenVariants[3]]) {
    final l = lookupAppLocalizations(Locale(v.language));

    group('vehicle limit, ${v.language}', () {
      Future<void> tryToAdd(WidgetTester tester) async {
        await pushRoute(tester, AppRoutes.vehicles);
        await tester.tap(find.text(l.actionAddVehicle));
        await tester.pumpAndSettle();
      }

      final form = find.widgetWithText(TextField, l.fieldVehicleName);

      testWidgets('the third vehicle is free, the fourth asks', (tester) async {
        await pump(tester, v);
        await tryToAdd(tester);
        expect(form, findsOneWidget);
      });

      testWidgets('watching an ad makes room for one more', (tester) async {
        await pump(tester, v, vehicles: 3);
        await tryToAdd(tester);
        expect(form, findsNothing);
        expect(find.text(l.vehicleLimitTitle), findsOneWidget);
        await tapText(tester, l.actionWatchAd);
        expect(form, findsOneWidget);
        expect(containerOf(tester).read(vehicleLimitProvider), 4);
        expect(await stored(tester), containsPair('ads.unlockedVehicles', '1'));
      });

      testWidgets('an ad closed early unlocks nothing', (tester) async {
        ads.reward = RewardResult.closedEarly;
        await pump(tester, v, vehicles: 3);
        await tryToAdd(tester);
        await tapText(tester, l.actionWatchAd);
        expect(find.text(l.adClosedEarly), findsOneWidget);
        expect(form, findsNothing);
        expect(containerOf(tester).read(vehicleLimitProvider), 3);
      });

      testWidgets('no ad, such as offline: the vehicle is free', (
        tester,
      ) async {
        ads.reward = RewardResult.noAd;
        await pump(tester, v, vehicles: 3);
        await tryToAdd(tester);
        await tapText(tester, l.actionWatchAd);
        expect(form, findsOneWidget);
        expect(find.text(l.adNotAvailable), findsOneWidget);
        // The next one asks again.
        expect(containerOf(tester).read(vehicleLimitProvider), 3);
      });

      testWidgets('without consent there is no ad, so it is free too', (
        tester,
      ) async {
        ads.consent = AdsConsent.no;
        await pump(tester, v, vehicles: 3);
        await tryToAdd(tester);
        await tapText(tester, l.actionWatchAd);
        expect(ads.calls, isNot(contains('rewarded')));
        expect(form, findsOneWidget);
      });

      testWidgets('Not now changes nothing', (tester) async {
        await pump(tester, v, vehicles: 3);
        await tryToAdd(tester);
        await tapText(tester, l.actionNotNow);
        expect(form, findsNothing);
        expect(find.text(l.actionAddVehicle), findsOneWidget);
      });

      testWidgets('getting Pro there goes straight on to the form', (
        tester,
      ) async {
        await pump(tester, v, vehicles: 3);
        await tryToAdd(tester);
        await tapText(tester, l.actionGetPro);
        await tapText(tester, l.actionBuyPro(_ltr(v, 'Rs 999')));
        expect(find.text(l.proOwnedTitle), findsOneWidget);
        await goBack(tester);
        expect(form, findsOneWidget);
      });
    });

    group('Pro, ${v.language}', () {
      final buy = l.actionBuyPro(_ltr(v, 'Rs 999'));

      testWidgets('bought from Settings, and remembered', (tester) async {
        await pump(tester, v);
        await pushRoute(tester, AppRoutes.settings);
        await tapText(tester, l.proTitle);
        for (final text in [l.proNoAds, l.proVehicles, l.proStaysFree]) {
          expect(find.text(text), findsOneWidget);
        }
        await tapText(tester, buy);
        expect(find.text(l.proOwnedBody), findsOneWidget);
        expect(find.text(buy), findsNothing);
        expect(await stored(tester), containsPair('pro.owned', 'true'));
        expect(containerOf(tester).read(vehicleLimitProvider), isNull);
      });

      testWidgets('a payment that is not finished does not give Pro yet', (
        tester,
      ) async {
        store.answer = ProEvent.pending;
        await pump(tester, v);
        await pushRoute(tester, AppRoutes.pro);
        await tapText(tester, buy);
        expect(find.text(l.proPending), findsOneWidget);
        expect(find.text(l.proOwnedTitle), findsNothing);
        // Paid later.
        store.happen(ProEvent.bought);
        await tester.pumpAndSettle();
        expect(find.text(l.proOwnedTitle), findsOneWidget);
      });

      testWidgets('cancelled is quiet; failed is explained', (tester) async {
        store.answer = ProEvent.cancelled;
        await pump(tester, v);
        await pushRoute(tester, AppRoutes.pro);
        await tapText(tester, buy);
        expect(find.byType(SnackBar), findsNothing);
        expect(find.text(buy), findsOneWidget);
        store.answer = ProEvent.failed;
        await tapText(tester, buy);
        expect(find.text(l.proFailed), findsOneWidget);
      });

      testWidgets('no answer from Google Play: said so, then tried again', (
        tester,
      ) async {
        store.priceText = null;
        await pump(tester, v);
        await pushRoute(tester, AppRoutes.pro);
        expect(find.text(l.proUnavailable), findsOneWidget);
        store.priceText = 'Rs 999';
        await tapText(tester, l.actionTryAgain);
        expect(find.text(buy), findsOneWidget);
      });

      testWidgets('restore: found, not found, no answer', (tester) async {
        await pump(tester, v);
        await pushRoute(tester, AppRoutes.pro);
        await tapText(tester, l.actionRestorePurchase);
        expect(find.text(l.proNotFound), findsOneWidget);
        store.owned = null;
        await tapText(tester, l.actionRestorePurchase);
        expect(find.text(l.proCheckFailed), findsOneWidget);
        store.owned = true;
        await tapText(tester, l.actionRestorePurchase);
        expect(find.text(l.proOwnedTitle), findsOneWidget);
      });
    });

    for (final scale in [1.0, 1.3]) {
      testWidgets('fits a small phone, ${v.language} x$scale', (tester) async {
        await pump(
          tester,
          v,
          vehicles: 3,
          size: const Size(360, 640),
          textScale: scale,
        );
        await pushRoute(tester, AppRoutes.pro);
        await tapText(tester, l.actionRestorePurchase);
        // The message at the bottom goes away by itself.
        await tester.pump(const Duration(seconds: 10));
        await tester.pumpAndSettle();
        await goBack(tester);
        await pushRoute(tester, AppRoutes.vehicles);
        await tapText(tester, l.actionAddVehicle);
        await tapText(tester, l.actionNotNow);
      });
    }
  }

  testWidgets('a purchase that was paid back ends Pro at the next start', (
    tester,
  ) async {
    await pump(tester, en, settings: {ProService.settingKey: 'true'});
    expect(await stored(tester), containsPair('pro.owned', 'false'));
    expect(containerOf(tester).read(hasProProvider).value, isFalse);
  });

  testWidgets('without internet Pro stays Pro', (tester) async {
    store.owned = null;
    await pump(tester, en, settings: {ProService.settingKey: 'true'});
    expect(await stored(tester), containsPair('pro.owned', 'true'));
    expect(containerOf(tester).read(hasProProvider).value, isTrue);
    expect(ads.calls, isEmpty);
  });
}

String _ltr(Variant v, String text) =>
    v.language == 'en' ? text : '\u2066$text\u2069';
