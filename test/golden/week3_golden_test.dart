@Tags(['golden'])
library;

import 'package:drive_saathi/app/providers.dart';
import 'package:drive_saathi/app/routes.dart';
import 'package:drive_saathi/features/dashboard/dashboard_screen.dart';
import 'package:drive_saathi/features/reminders/reminders_screen.dart';
import 'package:drive_saathi/features/reports/reports_screen.dart';
import 'package:drive_saathi/platform/alerts_platform.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/app_pump.dart';
import '../helpers/test_harness.dart';

Future<void> _matchGolden(String name) => expectLater(
  find.byType(MaterialApp),
  matchesGoldenFile('goldens/$name.png'),
);

void main() {
  setUpAll(loadAppFonts);

  for (final v in goldenVariants) {
    final prefs = v.preferences;

    testWidgets('dashboard with logs and reminders, ${v.name}', (tester) async {
      await pumpAppWithData(
        tester,
        prefs,
        seed: Seed.full,
        size: const Size(360, 1480),
      );
      expect(find.byType(DashboardScreen), findsOneWidget);
      await _matchGolden('dashboard_full_${v.name}');
    });

    testWidgets('reminders list, ${v.name}', (tester) async {
      await pumpAppWithData(tester, prefs, seed: Seed.full);
      await goRoute(tester, AppRoutes.reminders);
      expect(find.byType(RemindersScreen), findsOneWidget);
      await _matchGolden('reminders_${v.name}');
    });

    testWidgets('add reminder, ${v.name}', (tester) async {
      await pumpAppWithData(tester, prefs, seed: Seed.full);
      await pushRoute(tester, AppRoutes.addReminder);
      await _matchGolden('reminder_add_${v.name}');
    });

    testWidgets('mark reminder done, ${v.name}', (tester) async {
      final db = await pumpAppWithData(tester, prefs, seed: Seed.full);
      final oil = await tester.runAsync(
        () => (db.select(db.reminders)..limit(1)).getSingle(),
      );
      await pushRoute(tester, '${AppRoutes.reminderDone}?id=${oil!.id}');
      await _matchGolden('reminder_done_${v.name}');
    });

    testWidgets('reports, ${v.name}', (tester) async {
      await pumpAppWithData(
        tester,
        prefs,
        seed: Seed.full,
        size: const Size(360, 2560),
      );
      await goRoute(tester, AppRoutes.reports);
      expect(find.byType(ReportsScreen), findsOneWidget);
      await _matchGolden('reports_${v.name}');
    });

    testWidgets('ask for alerts, then alerts off, ${v.name}', (tester) async {
      await pumpAppWithData(
        tester,
        prefs,
        seed: Seed.full,
        extra: [
          alertsPlatformProvider.overrideWithValue(FakeAlerts(enabled: false)),
        ],
      );
      await _matchGolden('alerts_ask_${v.name}');
      await tester.tap(find.byType(TextButton).last);
      await tester.pumpAndSettle();
      await goRoute(tester, AppRoutes.reminders);
      await _matchGolden('reminders_alerts_off_${v.name}');
    });

    testWidgets('reports with nothing logged, ${v.name}', (tester) async {
      await pumpAppWithData(tester, prefs, seed: Seed.vehicleOnly);
      await goRoute(tester, AppRoutes.reports);
      await _matchGolden('reports_empty_${v.name}');
    });
  }
}
