import 'package:drive_saathi/app/flavor.dart';
import 'package:drive_saathi/app/providers.dart';
import 'package:drive_saathi/app/routes.dart';
import 'package:drive_saathi/features/history/history_screen.dart';
import 'package:drive_saathi/l10n/gen/app_localizations.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/app_pump.dart';

/// Every button says what it does to a screen reader, on every screen, in
/// the user's own language.
void main() {
  /// Labels and tooltips of everything on screen that can be tapped.
  List<String> tappable(WidgetTester tester) {
    final found = <String>[];
    void visit(SemanticsNode node) {
      // A switch in a row is one stop, read out with the row's text.
      if (node.isMergedIntoParent) return;
      final data = node.getSemanticsData();
      if (data.hasAction(SemanticsAction.tap) &&
          !data.flagsCollection.isHidden) {
        found.add(
          [
            data.label,
            data.tooltip,
            data.value,
            data.hint,
          ].where((s) => s.trim().isNotEmpty).join(' | '),
        );
      }
      node.visitChildren((child) {
        visit(child);
        return true;
      });
    }

    visit(
      tester.binding.rootPipelineOwner.semanticsOwner?.rootSemanticsNode ??
          tester.getSemantics(find.byType(MaterialApp)),
    );
    return found;
  }

  final english = RegExp('[A-Za-z]{3,}');
  // Names, plates, units and codes that are the same in every language.
  final sameEverywhere = RegExp(
    r'Honda|City|CD70|Wash and wax|Excise office|DriveSaathi|English|AED|PKR|SAR|LEA|LEB|MPG|km|CNG|LPG|'
    r'GBP|USD|EUR|KWD|OMR|BHD|QAR|CAD|AUD|Google Drive|Google Play|Pro',
  );

  for (final v in [goldenVariants[0], goldenVariants[2], goldenVariants[3]]) {
    final l = lookupAppLocalizations(Locale(v.language));

    Future<void> check(WidgetTester tester, String screen) async {
      final labels = tappable(tester);
      expect(labels, isNotEmpty, reason: screen);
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
      expect(tappable(tester), contains(l.keypadDelete));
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
