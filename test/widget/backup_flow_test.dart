import 'dart:async';
import 'dart:io';

import 'package:drive_saathi/app/providers.dart';
import 'package:drive_saathi/app/routes.dart';
import 'package:drive_saathi/core/format/app_formatters.dart';
import 'package:drive_saathi/data/backup/backup_format.dart';
import 'package:drive_saathi/data/backup/backup_service.dart';
import 'package:drive_saathi/data/db/app_database.dart';
import 'package:drive_saathi/data/repositories/settings_store.dart';
import 'package:drive_saathi/domain/country/currency.dart';
import 'package:drive_saathi/domain/preferences.dart';
import 'package:drive_saathi/domain/units.dart';
import 'package:drive_saathi/features/backup/backup_problem.dart';
import 'package:drive_saathi/features/backup/backup_screen.dart';
import 'package:drive_saathi/features/dashboard/dashboard_screen.dart';
import 'package:drive_saathi/features/onboarding/onboarding_screen.dart';
import 'package:drive_saathi/l10n/gen/app_localizations.dart';
import 'package:drive_saathi/platform/alerts_platform.dart';
import 'package:drive_saathi/platform/backup_platform.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/app_pump.dart';
import '../helpers/backup_fixture.dart';
import '../helpers/test_harness.dart';

/// Backup screen, restore preview, onboarding restore and "Open with", on
/// the whole app with a real database and real files.
void main() {
  late Directory root;
  late FakeBackupPlatform phone;
  late FakeAlerts alerts;

  setUp(() {
    root = Directory.systemTemp.createTempSync('backup_flow_test');
    phone = FakeBackupPlatform(root);
    alerts = _SlowAlerts();
  });
  tearDown(() => root.deleteSync(recursive: true));

  /// The fixture's backup: 2 vehicles, in Urdu.
  Future<String> urduBackup(WidgetTester tester) async {
    final path = '${root.path}/urdu.zip';
    await tester.runAsync(() async {
      final db = testDatabase();
      await saveFullFixture(db);
      final maker = Directory('${root.path}/maker');
      (await backupServiceFor(db, maker).create()).copySync(path);
      await db.close();
    });
    return path;
  }

  Future<AppDatabase> pump(
    WidgetTester tester,
    Variant v, {
    Seed seed = Seed.full,
    bool onboardingDone = true,
  }) => pumpAppWithData(
    tester,
    v.preferences,
    seed: seed,
    // Tall enough for the whole Backup page.
    size: const Size(360, 1900),
    savedSettings: true,
    onboardingDone: onboardingDone,
    extra: [
      backupPlatformProvider.overrideWithValue(phone),
      alertsPlatformProvider.overrideWithValue(alerts),
    ],
  );

  Future<T> read<T>(WidgetTester tester, Future<T> Function() body) async =>
      (await tester.runAsync(body)) as T;

  final languages = [goldenVariants[0], goldenVariants[2], goldenVariants[3]];
  final urdu = lookupAppLocalizations(const Locale('ur'));

  for (final v in languages) {
    final l = lookupAppLocalizations(Locale(v.language));
    final f = AppFormatters(
      languageCode: v.language,
      currency: CurrencyInfo.of(v.currency),
      distanceUnit: DistanceUnit.km,
      efficiencyUnit: EfficiencyUnit.kmPerLitre,
      digitStyle: v.preferences.digitStyle,
    );

    group(v.language, () {
      testWidgets('share: says what is inside first, then remembers when', (
        tester,
      ) async {
        await pump(tester, v);
        await pushRoute(tester, AppRoutes.settings);
        await tester.scrollUntilVisible(find.text(l.backupTitle), 200);
        expect(find.text(l.backupNever), findsOneWidget);
        await tester.tap(find.text(l.backupTitle));
        await tester.pumpAndSettle();

        expect(find.text(l.backupNever), findsWidgets);
        final note = tester.getRect(find.text(l.backupContents));
        final share = tester.getRect(find.text(l.actionShareBackup));
        expect(note.bottom, lessThan(share.top));

        // Closing the share sheet is not a backup.
        phone.shareAnswer = false;
        await tester.tap(find.text(l.actionShareBackup));
        await tester.pump();
        await pumpUntilFound(tester, find.text(l.actionShareBackup));
        expect(find.text(l.backupNever), findsWidgets);
        expect(phone.shared, isEmpty);

        phone.shareAnswer = true;
        await tester.tap(find.text(l.actionShareBackup));
        await pumpUntilFound(tester, find.text(l.backupShared));
        expect(find.text(l.backupLast(f.dateTime(testNow))), findsOneWidget);
        expect(phone.shared.single, endsWith('/DriveSaathi-2026-12-21.zip'));
        expect(
          Directory('${root.path}/cache/backup').listSync(),
          isEmpty,
          reason: 'the temporary file is deleted',
        );
      });

      testWidgets('save to phone, cancelled and done', (tester) async {
        await pump(tester, v);
        await pushRoute(tester, AppRoutes.backup);
        phone.saveAnswer = false;
        await tester.tap(find.text(l.actionSaveBackup));
        await tester.pump();
        expect(find.text(l.backupMaking), findsOneWidget);
        await pumpUntilFound(tester, find.text(l.actionShareBackup));
        expect(find.text(l.backupNever), findsWidgets);

        phone.saveAnswer = true;
        await tester.tap(find.text(l.actionSaveBackup));
        await pumpUntilFound(tester, find.text(l.backupSaved));
        expect(phone.saved, hasLength(1));
        expect(find.text(l.backupLast(f.dateTime(testNow))), findsOneWidget);
      });

      testWidgets('a full phone while saving is explained', (tester) async {
        await pump(tester, v);
        await pushRoute(tester, AppRoutes.backup);
        phone.problem = const BackupException(BackupProblem.noSpace);
        await tester.tap(find.text(l.actionSaveBackup));
        await pumpUntilFound(tester, find.text(l.backupFailedTitle));
        expect(find.text(l.problemNoSpace), findsOneWidget);
        await tester.tap(find.text(l.actionClose));
        await tester.pumpAndSettle();
        expect(find.text(l.backupNever), findsWidgets);
      });

      testWidgets('restore: preview, cancel, restore, undo', (tester) async {
        final db = await pump(tester, v);
        phone.pickAnswer = await urduBackup(tester);
        final before = await read(tester, () => dumpAll(db));
        await pushRoute(tester, AppRoutes.backup);

        // The preview shows the file, and what it would replace.
        await tester.tap(find.text(l.actionRestoreFile));
        await pumpUntilFound(tester, find.text(l.restoreAskTitle));
        expect(
          find.text(f.dateTime(DateTime(2026, 12, 21, 10))),
          findsOneWidget,
        );
        expect(find.textContaining('Toyota Corolla'), findsOneWidget);
        expect(find.textContaining('ہونڈا 125'), findsOneWidget);
        final now = await read(tester, backupServiceFor(db, root).current);
        final replaces = l.restoreReplaces(
          l.countVehicles(2),
          l.countLogs(now.logCount),
        );
        expect(find.textContaining(f.digits(replaces)), findsOneWidget);

        await tester.tap(find.text(l.actionCancel));
        await tester.pumpAndSettle();
        expect(await read(tester, () => dumpAll(db)), before);
        expect(Directory('${root.path}/cache/picked').listSync(), isEmpty);

        // An alert about the old data is still on the phone.
        expect(alerts.scheduled, isNotEmpty);
        alerts.shown.add(alerts.scheduled.values.first);

        // Restored: Home, in the backup's language, with its vehicles.
        await tester.tap(find.text(l.actionRestoreFile));
        await pumpUntilFound(tester, find.text(l.restoreAskTitle));
        await tester.tap(find.widgetWithText(FilledButton, l.actionRestore));
        await pumpUntilFound(tester, find.text(urdu.restoreDone));
        expect(find.byType(DashboardScreen), findsOneWidget);
        expect(find.byType(BackupScreen), findsNothing);
        expect(find.textContaining('ہونڈا 125'), findsWidgets);
        expect(find.textContaining('Honda City'), findsNothing);

        // Only the restored reminders have alerts.
        final live = await read(
          tester,
          () async => {
            for (final r in await db.select(db.reminders).get()) r.id,
          },
        );
        expect(alerts.scheduled, isNotEmpty);
        expect(
          live,
          containsAll({
            for (final a in [...alerts.scheduled.values, ...alerts.shown])
              a.reminderId,
          }),
        );

        await tester.tap(find.text(urdu.actionUndo));
        await pumpUntilFound(tester, find.text(l.undoRestoreDone));
        expect(find.textContaining('Honda City'), findsWidgets);
        final after = await read(tester, () => dumpAll(db));
        expect(visible(after), visible(before));
      });

      testWidgets('Android 7: explains holding before the picker', (
        tester,
      ) async {
        await pump(tester, v);
        phone
          ..holdToPick = true
          ..pickAnswer = await urduBackup(tester);
        await pushRoute(tester, AppRoutes.backup);
        await tester.tap(find.text(l.actionRestoreFile));
        await pumpUntilFound(tester, find.text(l.holdFileBody));
        await tester.tap(find.text(l.actionCancel));
        await tester.pumpAndSettle();
        expect(find.text(l.restoreAskTitle), findsNothing);

        await tester.tap(find.text(l.actionRestoreFile));
        await pumpUntilFound(tester, find.text(l.holdFileTitle));
        await tester.tap(find.text(l.actionContinue));
        await pumpUntilFound(tester, find.text(l.restoreAskTitle));
      });

      testWidgets('undo later, from the Backup screen, asks first', (
        tester,
      ) async {
        final db = await pump(tester, v);
        final before = visible(await read(tester, () => dumpAll(db)));
        final path = await urduBackup(tester);
        await read(tester, () async {
          final service = backupServiceFor(
            db,
            root,
            clock: () => DateTime(2026, 12, 21, 10),
          );
          await service.restore(await service.prepare(path));
        });
        await pushRoute(tester, AppRoutes.backup);
        final undo = find.widgetWithText(OutlinedButton, l.actionUndoRestore);
        await pumpUntilFound(tester, undo);
        await tester.tap(undo);
        await tester.pumpAndSettle();
        expect(find.text(l.undoRestoreAskBody), findsOneWidget);
        await tester.tap(
          find.widgetWithText(FilledButton, l.actionUndoRestore),
        );
        await pumpUntilFound(tester, find.text(l.undoRestoreDone));
        expect(visible(await read(tester, () => dumpAll(db))), before);
      });

      testWidgets('onboarding: restore from a file on the first step', (
        tester,
      ) async {
        await pump(tester, v, seed: Seed.none, onboardingDone: false);
        expect(find.byType(OnboardingScreen), findsOneWidget);
        phone.pickAnswer = await urduBackup(tester);
        await tester.tap(find.text(l.actionRestoreFile));
        await pumpUntilFound(tester, find.text(l.restoreAskTitle));
        expect(find.text(l.restoreNothingHere), findsOneWidget);

        await tester.tap(find.widgetWithText(FilledButton, l.actionRestore));
        await pumpUntilFound(tester, find.text(urdu.restoreDone));
        expect(find.byType(DashboardScreen), findsOneWidget);
        expect(find.textContaining('ہونڈا 125'), findsWidgets);

        // Undo on a new phone goes back to the first step.
        await tester.tap(find.text(urdu.actionUndo));
        await pumpUntilFound(tester, find.text(l.undoRestoreDone));
        expect(find.byType(OnboardingScreen), findsOneWidget);
        expect(alerts.scheduled, isEmpty);
      });

      testWidgets('open with, app closed: preview first, then restore', (
        tester,
      ) async {
        phone.openWith(await urduBackup(tester));
        await pump(tester, v);
        await pumpUntilFound(tester, find.text(l.restoreAskTitle));
        expect(find.textContaining('Toyota Corolla'), findsOneWidget);
        await tester.tap(find.widgetWithText(FilledButton, l.actionRestore));
        await pumpUntilFound(tester, find.text(urdu.restoreDone));
      });

      testWidgets('open with, app already open on any screen', (tester) async {
        final db = await pump(tester, v);
        final before = await read(tester, () => dumpAll(db));
        await pushRoute(tester, AppRoutes.addExpense);
        phone.openWith(await urduBackup(tester));
        await pumpUntilFound(tester, find.text(l.restoreAskTitle));
        expect(await read(tester, () => dumpAll(db)), before);

        // Another zip replaces the waiting preview and is refused politely.
        final photos = File('${root.path}/photos.zip');
        await tester.runAsync(
          () async => photos.writeAsBytesSync([
            0x50,
            0x4b,
            5,
            6,
            ...List.filled(18, 0),
          ]),
        );
        phone.openWith(photos.path);
        await pumpUntilFound(tester, find.text(l.restoreFailedTitle));
        expect(find.text(l.restoreAskTitle), findsNothing);
        expect(
          find.text(l.backupProblem(BackupProblem.notBackup, f)),
          findsOneWidget,
        );
        expect(find.text(l.restoreUnchanged), findsOneWidget);
        await tester.tap(find.text(l.actionClose));
        await tester.pumpAndSettle();
        expect(await read(tester, () => dumpAll(db)), before);
      });

      testWidgets('a bad file: its own message, and another try', (
        tester,
      ) async {
        await pump(tester, v);
        await pushRoute(tester, AppRoutes.backup);
        phone.problem = const BackupException(BackupProblem.unreadable);
        await tester.tap(find.text(l.actionRestoreFile));
        await pumpUntilFound(tester, find.text(l.restoreFailedTitle));
        expect(find.text(l.problemUnreadable), findsOneWidget);

        phone.pickAnswer = await urduBackup(tester);
        await tester.tap(find.text(l.actionChooseAnother));
        await pumpUntilFound(tester, find.text(l.restoreAskTitle));
      });

      test('every problem has its own message', () {
        final messages = {
          for (final p in BackupProblem.values) l.backupProblem(p, f),
        };
        expect(messages, hasLength(BackupProblem.values.length));
        // The file name to look for keeps Western digits.
        expect(
          l.backupProblem(BackupProblem.notZip, f),
          contains('DriveSaathi-2026-12-31.zip'),
        );
      });
    });
  }

  testWidgets('a file cannot interrupt a restore that is running', (
    tester,
  ) async {
    final v = languages.first;
    final l = lookupAppLocalizations(const Locale('en'));
    final slow = _SlowPhone(root);
    phone = slow;
    await pump(tester, v);
    final path = await urduBackup(tester);
    phone.openWith(path);
    await pumpUntilFound(tester, find.text(l.restoreAskTitle));
    final gate = slow.gate = Completer<void>();
    await tester.tap(find.widgetWithText(FilledButton, l.actionRestore));
    await tester.pump();
    expect(find.text(l.restoreWorking), findsOneWidget);
    // Neither back nor another file closes the sheet.
    phone.openWith(path);
    await tester.binding.handlePopRoute();
    await tester.tapAt(const Offset(180, 40));
    await tester.pumpAndSettle();
    expect(find.text(l.restoreWorking), findsOneWidget);
    gate.complete();
    await pumpUntilFound(tester, find.text(urdu.restoreDone));
    expect(find.text(l.restoreAskTitle), findsNothing);
    expect(find.text(urdu.restoreAskTitle), findsNothing);
  });

  testWidgets('Home and Reports show the same after reinstall and restore', (
    tester,
  ) async {
    /// Everything written on Home and on Reports, from top to bottom.
    Future<List<String>> texts() async {
      final all = <String>[];
      for (final tab in [AppRoutes.home, AppRoutes.reports]) {
        await goRoute(tester, tab);
        all.addAll(
          tester
              .widgetList<RichText>(find.byType(RichText))
              .map((t) => t.text.toPlainText()),
        );
      }
      return all;
    }

    const size = Size(360, 4000);
    final path = '${root.path}/mine.zip';
    final db = await pumpAppWithData(
      tester,
      goldenVariants[0].preferences,
      seed: Seed.full,
      size: size,
      savedSettings: true,
      extra: [backupPlatformProvider.overrideWithValue(phone)],
    );
    final before = await texts();
    expect(before.length, greaterThan(60));
    await tester.runAsync(() async {
      (await backupServiceFor(db, root).create()).copySync(path);
    });

    await tester.pumpWidget(const SizedBox());
    final newPhone = FakeBackupPlatform(root)..openWith(path);
    final newDb = await pumpAppWithData(
      tester,
      const AppPreferences(languageCode: 'ar'),
      seed: Seed.none,
      size: size,
      savedSettings: true,
      onboardingDone: false,
      extra: [backupPlatformProvider.overrideWithValue(newPhone)],
    );
    await pumpUntilFound(
      tester,
      find.byIcon(Icons.settings_backup_restore_rounded),
    );
    final arabic = lookupAppLocalizations(const Locale('ar'));
    await pumpUntilFound(tester, find.text(arabic.restoreAskTitle));
    await tester.tap(find.widgetWithText(FilledButton, arabic.actionRestore));
    final english = lookupAppLocalizations(const Locale('en'));
    await pumpUntilFound(tester, find.text(english.restoreDone));
    ScaffoldMessenger.of(tester.element(find.byType(DashboardScreen)))
        .clearSnackBars();
    await tester.pumpAndSettle();
    expect(await texts(), before);
    final settings = await read(tester, DriftSettingsStore(newDb).readAll);
    expect(settings['language'], 'en');
  });
}

/// Its storage answers only once [gate] opens.
class _SlowPhone extends FakeBackupPlatform {
  _SlowPhone(super.root);

  Completer<void>? gate;

  @override
  Future<BackupFolders> folders() async {
    await gate?.future;
    return super.folders();
  }
}

/// Clears slowly, as a busy phone does: whatever the app planned by itself
/// in the meantime is wiped too, and has to be planned again.
class _SlowAlerts extends FakeAlerts {
  @override
  Future<void> cancelAll() async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    await super.cancelAll();
  }
}
