@Tags(['golden'])
library;

import 'package:drive_saathi/app/providers.dart';
import 'package:drive_saathi/app/routes.dart';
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
    testWidgets('about, ${v.name}', (tester) async {
      await pumpAppWithData(
        tester,
        v.preferences,
        extra: [shownVersionProvider.overrideWithValue('0.9.0 (1)')],
      );
      await pushRoute(tester, AppRoutes.about);
      await _matchGolden('about_${v.name}');
    });
  }
}
