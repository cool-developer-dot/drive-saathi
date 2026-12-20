import 'package:drive_saathi/app/flavor.dart';
import 'package:drive_saathi/app/providers.dart';
import 'package:drive_saathi/app/routes.dart';
import 'package:drive_saathi/core/widgets/spending_bar_chart.dart';
import 'package:drive_saathi/data/db/app_database.dart';
import 'package:drive_saathi/domain/enums.dart';
import 'package:drive_saathi/domain/units.dart';
import 'package:drive_saathi/features/reminders/reminders_screen.dart';
import 'package:drive_saathi/l10n/gen/app_localizations.dart';
import 'package:drive_saathi/platform/alerts_platform.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/app_pump.dart';
import '../helpers/test_harness.dart';

/// Week 3 exit check: every new or changed screen fits a 5.5-inch phone
/// (360 x 640 dp) in all three languages, also with larger text. Any
/// overflow fails the test; each screen is scrolled to its end, and its
/// main buttons must stay tappable.
void main() {
  setUpAll(loadAppFonts);

  final languages = [goldenVariants[0], goldenVariants[2], goldenVariants[3]];
  const small = Size(360, 640);

  void expectTappable(Finder finder, String reason) =>
      expect(finder.hitTestable(), findsWidgets, reason: reason);

  /// The screen's vertical list.
  final vertical = find.byWidgetPredicate(
    (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
  );

  /// Scrolls the main list until [finder] is on screen, building (and so
  /// laying out) every card on the way.
  Future<void> scrollTo(WidgetTester tester, Finder finder) async {
    await tester.scrollUntilVisible(
      finder,
      200,
      scrollable: vertical.first,
      maxScrolls: 80,
    );
    await tester.pumpAndSettle();
  }

  for (final v in languages) {
    final l = lookupAppLocalizations(Locale(v.language));
    final seven = v.preferences.digitStyle == DigitStyle.arabicIndic
        ? '٧'
        : '7';
    for (final textScale in [1.0, 1.3]) {
      final name = '${v.language}, text x$textScale';

      Future<AppDatabase> pump(
        WidgetTester tester, {
        Seed seed = Seed.full,
        List<Override> extra = const [],
      }) => pumpAppWithData(
        tester,
        v.preferences,
        seed: seed,
        size: small,
        textScale: textScale,
        extra: extra,
      );

      testWidgets('dashboard, $name', (tester) async {
        await pump(tester);
        expectTappable(find.text(l.dashboardSpentThisMonth), 'hero');
        await scrollTo(tester, find.text(l.dueNextTitle));
        await scrollTo(tester, find.byType(SpendingBarChart));
        await scrollTo(tester, find.text(l.recentActivityTitle));
      });

      testWidgets('dashboard before any fill-up, $name', (tester) async {
        await pump(tester, seed: Seed.vehicleOnly);
        expectTappable(find.text(l.emptyDashboardTitle), 'first fill-up');
        await scrollTo(tester, find.text(l.addFuelTitle).last);
        expectTappable(find.text(l.addFuelTitle).last, 'add fuel button');
      });

      testWidgets('reminders list, $name', (tester) async {
        await pump(tester);
        await goRoute(tester, AppRoutes.reminders);
        expectTappable(find.byTooltip(l.actionAddReminder), 'add reminder');
        expectTappable(find.byType(ReminderRow), 'rows');
        // The last row: token tax, waiting for its date.
        await scrollTo(tester, find.text(l.actionSetDate));
      });

      testWidgets('reminders with alerts off, $name', (tester) async {
        await pump(
          tester,
          extra: [
            alertsPlatformProvider.overrideWithValue(
              FakeAlerts(enabled: false),
            ),
          ],
        );
        // The ask after onboarding comes first.
        expectTappable(find.text(l.actionAllow), 'allow');
        expectTappable(find.text(l.actionNotNow), 'not now');
        await tester.tap(find.text(l.actionNotNow));
        await tester.pumpAndSettle();
        await goRoute(tester, AppRoutes.reminders);
        expectTappable(find.text(l.actionTurnOn), 'banner button');
        expectTappable(find.byType(ReminderRow), 'rows under banner');
      });

      testWidgets('reminders empty, $name', (tester) async {
        await pump(tester, seed: Seed.vehicleOnly);
        await goRoute(tester, AppRoutes.reminders);
        expectTappable(find.text(l.remindersEmptyTitle), 'empty');
      });

      testWidgets('reminder add, date and km, $name', (tester) async {
        await pump(tester);
        await pushRoute(tester, AppRoutes.addReminder);
        expectTappable(find.text(l.actionSave), 'save');
        await tester.tap(find.text(l.trackByBoth));
        await tester.pumpAndSettle();
        expectTappable(find.text(l.actionSave), 'save with both');
        await scrollTo(tester, find.text(l.fieldReminderOn));
      });

      testWidgets('reminder edit and mark done, $name', (tester) async {
        final db = await pump(tester);
        final oil = await tester.runAsync(
          () =>
              (db.select(db.reminders)
                    ..where((r) => r.kind.equalsValue(ReminderKind.oilChange))
                    ..limit(1))
                  .getSingle(),
        );
        await pushRoute(
          tester,
          AppRoutes.edit(AppRoutes.editReminder, oil!.id),
        );
        expectTappable(find.text(l.actionSave), 'edit save');
        await tester.tap(find.byTooltip(l.actionClose));
        await tester.pumpAndSettle();
        await pushRoute(tester, '${AppRoutes.reminderDone}?id=${oil.id}');
        expectTappable(find.text(l.actionSave), 'done save');
        expectTappable(find.text(seven), 'done keypad');
      });

      testWidgets('reports, $name', (tester) async {
        await pump(tester);
        await goRoute(tester, AppRoutes.reports);
        expectTappable(find.text(l.allVehicles), 'vehicle filter');
        await scrollTo(tester, find.text(l.reportWhereTitle));
        await scrollTo(tester, find.text(l.reportMonthlyTitle));
        await scrollTo(tester, find.text(l.statEfficiency));
        await scrollTo(tester, find.text(l.reportYearlyTitle));
      });

      testWidgets('reports empty, $name', (tester) async {
        await pump(tester, seed: Seed.vehicleOnly);
        await goRoute(tester, AppRoutes.reports);
        expect(find.text(l.reportsEmptyTitle), findsOneWidget);
      });

      testWidgets('settings with dev tools, $name', (tester) async {
        await pump(
          tester,
          extra: [appFlavorProvider.overrideWithValue(AppFlavor.dev)],
        );
        await pushRoute(tester, AppRoutes.settings);
        await scrollTo(tester, find.text(l.devAlertTime));
        expectTappable(find.text(l.devRunReminderCheck), 'check now');
      });
    }
  }
}
