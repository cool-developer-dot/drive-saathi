@Tags(['golden'])
library;

import 'dart:io';

import 'package:drive_saathi/app/providers.dart';
import 'package:drive_saathi/app/routes.dart';
import 'package:drive_saathi/core/widgets/option_sheet.dart';
import 'package:drive_saathi/data/backup/backup_format.dart';
import 'package:drive_saathi/data/feedback/feedback_sender.dart';
import 'package:drive_saathi/features/history/history_screen.dart';
import 'package:drive_saathi/l10n/gen/app_localizations.dart';
import 'package:drive_saathi/platform/backup_platform.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/app_pump.dart';
import '../helpers/backup_fixture.dart';
import '../helpers/sample_data.dart';
import '../helpers/test_harness.dart';

Future<void> _matchGolden(String name) => expectLater(
  find.byType(MaterialApp),
  matchesGoldenFile('goldens/$name.png'),
);

void main() {
  setUpAll(loadAppFonts);

  late Directory root;
  late FakeBackupPlatform phone;
  setUp(() {
    root = Directory.systemTemp.createTempSync('week4_golden_test');
    phone = FakeBackupPlatform(root);
  });
  tearDown(() => root.deleteSync(recursive: true));

  for (final v in goldenVariants) {
    final l = lookupAppLocalizations(Locale(v.language));

    Future<void> pump(
      WidgetTester tester, {
      Seed seed = Seed.full,
      Size size = const Size(360, 800),
      bool onboardingDone = true,
    }) => pumpAppWithData(
      tester,
      v.preferences,
      seed: seed,
      size: size,
      savedSettings: true,
      onboardingDone: onboardingDone,
      extra: [
        backupPlatformProvider.overrideWithValue(phone),
        // The form as the store app shows it.
        feedbackSenderProvider.overrideWithValue(
          TestFeedbackSender(isTest: false),
        ),
      ],
    );

    Future<void> makeBackup(WidgetTester tester) => tester.runAsync(() async {
      final db = testDatabase();
      await saveFullFixture(db);
      final maker = Directory('${root.path}/maker');
      final file = await backupServiceFor(db, maker).create();
      phone.pickAnswer = file.copySync('${root.path}/mine.zip').path;
      await db.close();
    });

    testWidgets('backup screen, ${v.name}', (tester) async {
      await pump(tester);
      await pushRoute(tester, AppRoutes.backup);
      await _matchGolden('backup_${v.name}');
    });

    testWidgets('restore preview, then undo card, ${v.name}', (tester) async {
      await makeBackup(tester);
      await pump(tester, size: const Size(360, 1040));
      await pushRoute(tester, AppRoutes.backup);
      await tester.tap(find.text(l.actionRestoreFile));
      await pumpUntilFound(tester, find.text(l.restoreAskTitle));
      await _matchGolden('restore_preview_${v.name}');
    });

    testWidgets('backup screen after a restore, ${v.name}', (tester) async {
      await makeBackup(tester);
      await pump(tester, size: const Size(360, 1040));
      await tester.runAsync(() async {
        final container = ProviderScope.containerOf(
          tester.element(find.byType(MaterialApp)),
        );
        final service = container.read(backupServiceProvider);
        await service.markBackedUp();
        await service.restore(await service.prepare(phone.pickAnswer!));
        container.invalidate(backupStatusProvider);
      });
      await pushRoute(tester, AppRoutes.backup);
      await pumpUntilFound(tester, find.byIcon(Icons.undo_rounded));
      await _matchGolden('backup_undo_${v.name}');
    });

    testWidgets('a file that cannot be restored, ${v.name}', (tester) async {
      await pump(tester);
      await pushRoute(tester, AppRoutes.backup);
      phone.problem = const BackupException(BackupProblem.notBackup);
      await tester.tap(find.text(l.actionRestoreFile));
      await pumpUntilFound(tester, find.text(l.restoreFailedTitle));
      await _matchGolden('restore_problem_${v.name}');
    });

    testWidgets('first step with restore, ${v.name}', (tester) async {
      await pump(tester, seed: Seed.none, onboardingDone: false);
      expect(find.text(l.actionRestoreFile), findsOneWidget);
      await _matchGolden('onboarding_language_${v.name}');
    });

    testWidgets('feedback, ${v.name}', (tester) async {
      await pump(tester);
      await pushRoute(tester, AppRoutes.feedback);
      await _matchGolden('feedback_${v.name}');
    });

    testWidgets('settings, ${v.name}', (tester) async {
      await pump(tester, size: const Size(360, 1300));
      await pushRoute(tester, AppRoutes.settings);
      await _matchGolden('settings_${v.name}');
    });
  }

  // Sheets, dialogs and messages, for mirroring.
  for (final v in [goldenVariants[2], goldenVariants[3]]) {
    final l = lookupAppLocalizations(Locale(v.language));

    testWidgets('quick log sheet, ${v.name}', (tester) async {
      await pumpAppWithData(tester, v.preferences, seed: Seed.full);
      await tester.tap(find.byTooltip(l.quickLogTitle));
      await tester.pumpAndSettle();
      await _matchGolden('sheet_quick_log_${v.name}');
    });

    testWidgets('option sheet, ${v.name}', (tester) async {
      await pumpAppWithData(tester, v.preferences, seed: Seed.none);
      showOptionSheet<String>(
        tester.element(find.byType(Scaffold).first),
        title: l.fieldCountry,
        options: [
          SheetOption('PK', l.countryPk),
          SheetOption('AE', l.countryAe),
          SheetOption('GB', l.countryGb),
        ],
        selected: 'AE',
      );
      await tester.pumpAndSettle();
      await _matchGolden('sheet_options_${v.name}');
    });

    testWidgets('date picker, ${v.name}', (tester) async {
      await pumpAppWithData(tester, v.preferences, seed: Seed.full);
      await pushRoute(tester, AppRoutes.addExpense);
      await tester.tap(find.text(l.fieldDate));
      await tester.pumpAndSettle();
      await _matchGolden('dialog_date_${v.name}');
    });

    testWidgets('delete vehicle question, ${v.name}', (tester) async {
      await pumpAppWithData(tester, v.preferences, seed: Seed.full);
      await pushRoute(tester, '${AppRoutes.editVehicle}?id=$cityId');
      await tester.tap(find.byTooltip(l.actionDelete));
      await tester.pumpAndSettle();
      await _matchGolden('dialog_delete_vehicle_${v.name}');
    });

    testWidgets('swipe to edit, swipe to delete, undo, ${v.name}', (
      tester,
    ) async {
      await pumpAppWithData(tester, v.preferences, seed: Seed.full);
      await goRoute(tester, AppRoutes.history);
      final row = find.byType(HistoryRow).first;
      // In Urdu and Arabic, "forward" is a swipe to the left.
      final edit = await tester.startGesture(tester.getCenter(row));
      await edit.moveBy(const Offset(-30, 0));
      await edit.moveBy(const Offset(-90, 0));
      await tester.pump();
      await _matchGolden('swipe_edit_${v.name}');
      await edit.moveBy(const Offset(120, 0));
      await edit.up();
      await tester.pumpAndSettle();

      await tester.drag(row, const Offset(340, 0));
      await tester.pumpAndSettle();
      expect(find.text(l.actionUndo), findsOneWidget);
      await _matchGolden('message_undo_${v.name}');
    });
  }
}
