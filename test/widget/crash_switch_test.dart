import 'package:drive_saathi/app/providers.dart';
import 'package:drive_saathi/app/routes.dart';
import 'package:drive_saathi/data/crash/crash_reports.dart';
import 'package:drive_saathi/data/repositories/settings_store.dart';
import 'package:drive_saathi/l10n/gen/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/app_pump.dart';
import '../helpers/fake_crash_platform.dart';

void main() {
  for (final v in [goldenVariants[0], goldenVariants[2], goldenVariants[3]]) {
    final l = lookupAppLocalizations(Locale(v.language));

    testWidgets('${v.language}: the switch stops crash reports at once', (
      tester,
    ) async {
      final platform = FakeCrashPlatform();
      final settings = MemorySettingsStore();
      final reports = CrashReports(platform: platform, settings: settings);
      await reports.start();
      await pumpAppWithData(
        tester,
        v.preferences,
        extra: [crashReportsProvider.overrideWithValue(reports)],
      );
      await pushRoute(tester, AppRoutes.settings);
      final row = find.widgetWithText(SwitchListTile, l.settingsCrashReports);
      await tester.scrollUntilVisible(row, 200);
      await tester.ensureVisible(row);
      await tester.pumpAndSettle();
      expect(find.text(l.settingsCrashReportsBody), findsOneWidget);
      expect(tester.widget<SwitchListTile>(row).value, isTrue);

      await tester.tap(row);
      reports.record(StateError('at once'), null);
      await tester.pumpAndSettle();
      expect(tester.widget<SwitchListTile>(row).value, isFalse);
      expect(platform.events, ['on', 'off']);
      expect((await settings.readAll())[CrashReports.settingKey], 'false');

      await tester.tap(row);
      await tester.pumpAndSettle();
      expect(tester.widget<SwitchListTile>(row).value, isTrue);
      reports.record(StateError('on again'), null);
      await tester.pumpAndSettle();
      expect(platform.events, ['on', 'off', 'on', 'send']);
    });

    testWidgets('${v.language}: feedback and the switch are two rows', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpAppWithData(tester, v.preferences);
      await pushRoute(tester, AppRoutes.settings);
      final row = find.widgetWithText(SwitchListTile, l.settingsCrashReports);
      await tester.scrollUntilVisible(row, 200);
      await tester.ensureVisible(row);
      await tester.pumpAndSettle();
      // Voice control taps the middle of what it finds.
      final feedback = tester.getSemantics(find.text(l.feedbackTitle));
      expect(feedback.label, startsWith(l.feedbackTitle));
      expect(
        feedback.rect.height,
        lessThan(
          tester
                  .getSize(find.widgetWithText(ListTile, l.feedbackTitle))
                  .height +
              1,
        ),
      );
      handle.dispose();
    });
  }
}
