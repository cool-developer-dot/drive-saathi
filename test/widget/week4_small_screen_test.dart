import 'dart:io';

import 'package:drive_saathi/app/flavor.dart';
import 'package:drive_saathi/app/providers.dart';
import 'package:drive_saathi/app/routes.dart';
import 'package:drive_saathi/data/backup/backup_format.dart';
import 'package:drive_saathi/data/feedback/feedback_sender.dart';
import 'package:drive_saathi/features/backup/backup_problem.dart';
import 'package:drive_saathi/l10n/gen/app_localizations.dart';
import 'package:drive_saathi/platform/backup_platform.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/app_pump.dart';
import '../helpers/backup_fixture.dart';
import '../helpers/test_harness.dart';

/// Every new screen fits a 5.5-inch phone (360 x 640 dp) in all three
/// languages, also with larger text. Any overflow fails the test, and the
/// main buttons must be reachable.
void main() {
  setUpAll(loadAppFonts);

  late Directory root;
  late FakeBackupPlatform phone;
  late TestFeedbackSender sender;
  setUp(() {
    root = Directory.systemTemp.createTempSync('week4_small_test');
    phone = FakeBackupPlatform(root);
    sender = TestFeedbackSender();
  });
  tearDown(() => root.deleteSync(recursive: true));

  /// Scrolls with a finger on the page's edge until [finder] can be tapped.
  Future<void> reach(
    WidgetTester tester,
    Finder finder, {
    Offset from = const Offset(6, 200),
  }) async {
    for (final step in [-120.0, 120.0]) {
      for (var i = 0; i < 30 && finder.hitTestable().evaluate().isEmpty; i++) {
        await tester.dragFrom(from, Offset(0, step));
        await tester.pumpAndSettle();
      }
    }
    expect(finder.hitTestable(), findsOneWidget);
  }

  for (final v in [goldenVariants[0], goldenVariants[2], goldenVariants[3]]) {
    final l = lookupAppLocalizations(Locale(v.language));
    for (final textScale in [1.0, 1.3]) {
      final name = '${v.language}, text x$textScale';

      Future<void> pump(
        WidgetTester tester, {
        Seed seed = Seed.full,
        bool onboardingDone = true,
      }) => pumpAppWithData(
        tester,
        v.preferences,
        seed: seed,
        size: const Size(360, 640),
        textScale: textScale,
        savedSettings: true,
        onboardingDone: onboardingDone,
        extra: [
          backupPlatformProvider.overrideWithValue(phone),
          appFlavorProvider.overrideWithValue(AppFlavor.dev),
          feedbackSenderProvider.overrideWithValue(sender),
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

      testWidgets('backup, preview, restore, undo, $name', (tester) async {
        await makeBackup(tester);
        await pump(tester);
        await tester.runAsync(() async {
          final container = ProviderScope.containerOf(
            tester.element(find.byType(MaterialApp)),
          );
          final service = container.read(backupServiceProvider);
          await service.restore(await service.prepare(phone.pickAnswer!));
          container.invalidate(backupStatusProvider);
        });
        await pushRoute(tester, AppRoutes.backup);
        await reach(tester, find.text(l.actionShareBackup));
        await reach(tester, find.text(l.actionSaveBackup));
        await reach(tester, find.text(l.actionUndoRestore));
        await tester.tap(find.text(l.actionUndoRestore));
        await tester.pumpAndSettle();
        expect(find.text(l.undoRestoreAskBody), findsOneWidget);
        await tester.tap(find.text(l.actionCancel));
        await tester.pumpAndSettle();

        await reach(tester, find.text(l.actionRestoreFile));
        await tester.tap(find.text(l.actionRestoreFile));
        await pumpUntilFound(tester, find.text(l.restoreAskTitle));
        const inSheet = Offset(180, 400);
        final restore = find.widgetWithText(FilledButton, l.actionRestore);
        await reach(tester, restore, from: inSheet);
        await reach(tester, find.text(l.actionCancel), from: inSheet);
      });

      testWidgets('every problem, $name', (tester) async {
        await pump(tester);
        await pushRoute(tester, AppRoutes.backup);
        for (final problem in BackupProblem.values) {
          phone.problem = BackupException(problem);
          await reach(tester, find.text(l.actionRestoreFile));
          await tester.tap(find.text(l.actionRestoreFile));
          await pumpUntilFound(tester, find.text(l.restoreFailedTitle));
          expect(find.byType(BackupProblemCard), findsOneWidget);
          await reach(
            tester,
            find.text(l.actionChooseAnother),
            from: const Offset(180, 400),
          );
          await reach(
            tester,
            find.text(l.actionClose),
            from: const Offset(180, 400),
          );
          await tester.tap(find.text(l.actionClose));
          await tester.pumpAndSettle();
        }
      });

      testWidgets('first step, $name', (tester) async {
        await pump(tester, seed: Seed.none, onboardingDone: false);
        await reach(tester, find.text(l.actionRestoreFile));
        await reach(tester, find.text(l.actionContinue));
      });

      testWidgets('feedback, also with the keyboard open, $name', (
        tester,
      ) async {
        await pump(tester);
        await pushRoute(tester, AppRoutes.feedback);
        tester.view.viewInsets = const FakeViewPadding(bottom: 560);
        addTearDown(tester.view.resetViewInsets);
        await tester.pumpAndSettle();
        await tester.enterText(find.byType(TextField).first, 'م' * 900);
        await reach(tester, find.text(l.actionSend));
        // The longest message there is, over the keyboard.
        sender.failNext = FeedbackFailure.tooSlow;
        await tester.tap(find.text(l.actionSend));
        await tester.pumpAndSettle();
        expect(find.text(l.feedbackTooSlow), findsOneWidget);
      });

      testWidgets('settings, $name', (tester) async {
        await pump(tester);
        await pushRoute(tester, AppRoutes.settings);
        await reach(tester, find.text(l.feedbackTitle));
        await reach(tester, find.text(l.settingsCrashReports));
        await reach(tester, find.text(l.settingsCrashReportsBody));
        await reach(tester, find.text(l.aboutTitle));
      });
    }
  }
}
