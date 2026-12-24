import 'package:drive_saathi/app/flavor.dart';
import 'package:drive_saathi/app/providers.dart';
import 'package:drive_saathi/app/routes.dart';
import 'package:drive_saathi/data/ads/ads_platform.dart';
import 'package:drive_saathi/features/history/history_screen.dart';
import 'package:drive_saathi/l10n/gen/app_localizations.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/app_pump.dart';
import '../helpers/fake_ads.dart';

class Button {
  const Button(this.label, this.place, this.around);

  final String label;
  final Rect place;
  final Button? around;
}

/// Every button says what it does to a screen reader, on every screen, in
/// the user's own language.
void main() {
  /// Label, tooltip and place of everything on screen that can be tapped, and
  /// the button it is part of.
  List<Button> tappable(WidgetTester tester) {
    final found = <Button>[];
    void visit(SemanticsNode node, Matrix4 parent, Button? around) {
      // A switch in a row is one stop, read out with the row's text.
      if (node.isMergedIntoParent) return;
      final here = node.transform == null
          ? parent
          : parent.multiplied(node.transform!);
      final data = node.getSemanticsData();
      var button = around;
      if (data.hasAction(SemanticsAction.tap) &&
          !data.flagsCollection.isHidden) {
        button = Button(
          [
            data.label,
            data.tooltip,
            data.value,
            data.hint,
          ].where((s) => s.trim().isNotEmpty).join(' | '),
          MatrixUtils.transformRect(here, node.rect),
          around,
        );
        found.add(button);
      }
      node.visitChildren((child) {
        visit(child, here, button);
        return true;
      });
    }

    visit(
      tester.binding.rootPipelineOwner.semanticsOwner?.rootSemanticsNode ??
          tester.getSemantics(find.byType(MaterialApp)),
      Matrix4.identity(),
      null,
    );
    return found;
  }

  final english = RegExp('[A-Za-z]{3,}');
  // Names, addresses, plates, units and codes that are the same in every language.
  final sameEverywhere = RegExp(
    r'\S+@\S+|Honda|City|CD70|Wash and wax|Excise office|DriveSaathi|English|AED|PKR|SAR|LEA|LEB|MPG|km|CNG|LPG|'
    r'GBP|USD|EUR|KWD|OMR|BHD|QAR|CAD|AUD|Google Drive|Google Play|Pro',
  );

  for (final v in [goldenVariants[0], goldenVariants[2], goldenVariants[3]]) {
    final l = lookupAppLocalizations(Locale(v.language));

    Future<void> check(WidgetTester tester, String screen) async {
      final buttons = tappable(tester);
      final labels = [for (final b in buttons) b.label];
      expect(labels, isNotEmpty, reason: screen);
      // Voice control taps the middle of what it finds. A row that is not
      // kept apart is found as the whole card or bar, with the other buttons
      // inside. Only two cards have a button of their own on purpose.
      final material = MaterialLocalizations.of(
        tester.element(find.byType(Scaffold).first),
      );
      final onPurpose = [l.actionSetDate, material.showMenuTooltip];
      for (final button in buttons) {
        final around = button.around;
        if (around == null) continue;
        expect(
          button.label,
          isIn(onPurpose),
          reason: 'is part of "${around.label}" on $screen',
        );
        expect(button.place.contains(around.place.center), isFalse);
      }
      for (final label in labels) {
        expect(label, isNotEmpty, reason: 'a button on $screen: $labels');
        if (v.language != 'en') {
          expect(
            label.replaceAll(sameEverywhere, ''),
            isNot(matches(english)),
            reason: 'English on $screen',
          );
        }
      }
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    }

    Future<void> pump(
      WidgetTester tester, {
      Seed seed = Seed.full,
      bool onboardingDone = true,
    }) => pumpAppWithData(
      tester,
      v.preferences,
      seed: seed,
      size: const Size(360, 1100),
      onboardingDone: onboardingDone,
      extra: [appFlavorProvider.overrideWithValue(AppFlavor.dev)],
    );

    testWidgets('tabs, ${v.language}', (tester) async {
      final handle = tester.ensureSemantics();
      await pump(tester);
      for (final tab in [
        AppRoutes.home,
        AppRoutes.history,
        AppRoutes.reports,
        AppRoutes.reminders,
      ]) {
        await goRoute(tester, tab);
        await check(tester, tab);
      }
      // The bottom bar works from a screen reader, not only by touch.
      await goRoute(tester, AppRoutes.home);
      final history = find.semantics.byLabel(l.navHistory);
      tester.semantics.tap(history);
      await tester.pumpAndSettle();
      expect(find.byType(HistoryScreen), findsOneWidget);

      await tester.tap(find.byTooltip(l.quickLogTitle));
      await tester.pumpAndSettle();
      await check(tester, 'quick log sheet');
      handle.dispose();
    });

    testWidgets('forms and pages, ${v.language}', (tester) async {
      final handle = tester.ensureSemantics();
      await pump(tester);
      for (final page in [
        AppRoutes.addFuel,
        AppRoutes.addExpense,
        AppRoutes.addService,
        AppRoutes.addOdometer,
        AppRoutes.addReminder,
        AppRoutes.vehicles,
        AppRoutes.addVehicle,
        AppRoutes.settings,
        AppRoutes.backup,
        AppRoutes.feedback,
      ]) {
        await pushRoute(tester, page);
        await check(tester, page);
      }
      await pushRoute(tester, AppRoutes.addFuel);
      expect(tappable(tester).map((b) => b.label), contains(l.keypadDelete));
      handle.dispose();
    });

    testWidgets('with ads and Pro, in Europe, ${v.language}', (tester) async {
      final handle = tester.ensureSemantics();
      final ads = FakeAds(
        consent: const AdsConsent(canRequestAds: true, canChange: true),
      );
      await pumpAppWithData(
        tester,
        v.preferences,
        // Tall, to have every row of Settings on screen.
        size: const Size(360, 2600),
        extra: [
          appFlavorProvider.overrideWithValue(AppFlavor.dev),
          adsPlatformProvider.overrideWithValue(ads),
          adsSetUpProvider.overrideWithValue(true),
        ],
      );
      for (final page in [
        AppRoutes.settings,
        AppRoutes.pro,
        AppRoutes.about,
        AppRoutes.backup,
        AppRoutes.vehicles,
      ]) {
        await pushRoute(tester, page);
        await check(tester, page);
      }
      await pushRoute(tester, AppRoutes.settings);
      expect(
        tappable(tester).map((b) => b.label),
        contains(startsWith(l.settingsAdChoices)),
      );
      handle.dispose();
    });

    testWidgets('onboarding, ${v.language}', (tester) async {
      final handle = tester.ensureSemantics();
      await pump(tester, seed: Seed.none, onboardingDone: false);
      await check(tester, 'first step');
      handle.dispose();
    });
  }
}
