@Tags(['golden'])
library;

import 'package:drive_saathi/features/dashboard/dashboard_screen.dart';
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
  }
}
