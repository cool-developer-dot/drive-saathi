import 'dart:io';

import 'package:drive_saathi/app/providers.dart';
import 'package:drive_saathi/app/routes.dart';
import 'package:drive_saathi/data/db/app_database.dart';
import 'package:drive_saathi/data/drive/drive_storage.dart';
import 'package:drive_saathi/features/dashboard/dashboard_screen.dart';
import 'package:drive_saathi/l10n/gen/app_localizations.dart';
import 'package:drive_saathi/platform/backup_platform.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/app_pump.dart';
import '../helpers/backup_fixture.dart';
import '../helpers/test_harness.dart';

void main() {
  late Directory root;
  late TestDriveStorage drive;

  setUp(() {
    root = Directory.systemTemp.createTempSync('drive_card_test');
    drive = TestDriveStorage(Directory('${root.path}/drive'), isTest: false);
  });
  tearDown(() => root.deleteSync(recursive: true));

  Future<AppDatabase> pump(
    WidgetTester tester,
    Variant v, {
    Seed seed = Seed.full,
    bool onboardingDone = true,
    Size size = const Size(360, 2100),
    double textScale = 1,
    bool offers = true,
  }) => pumpAppWithData(
    tester,
    v.preferences,
    seed: seed,
    size: size,
    textScale: textScale,
    savedSettings: true,
    onboardingDone: onboardingDone,
    extra: [
      backupPlatformProvider.overrideWithValue(FakeBackupPlatform(root)),
      driveStorageProvider.overrideWithValue(drive),
      offersDriveProvider.overrideWithValue(offers),
    ],
  );

  /// [copies] of the fixture's backup, with 2 vehicles and in Urdu, in Drive.
  Future<void> putInDrive(WidgetTester tester, int copies) =>
      tester.runAsync(() async {
        final db = testDatabase();
        await saveFullFixture(db);
        final maker = Directory('${root.path}/maker');
        final file = await backupServiceFor(db, maker).create();
        await db.close();
        drive.connected = true;
        for (var i = 0; i < copies; i++) {
          await drive.upload(file.path);
        }
        drive.connected = false;
      });

  Future<void> tapText(WidgetTester tester, String text) async {
    if (find.text(text).evaluate().isEmpty) {
      await tester.scrollUntilVisible(
        find.text(text),
        120,
        scrollable: find.byType(Scrollable).hitTestable().first,
      );
    }
    await tester.ensureVisible(find.text(text));
    await tester.pumpAndSettle();
    await tester.tap(find.text(text));
  }

  ProviderContainer containerOf(WidgetTester tester) =>
      ProviderScope.containerOf(tester.element(find.byType(MaterialApp)));

  for (final v in [goldenVariants[0], goldenVariants[2], goldenVariants[3]]) {
    final l = lookupAppLocalizations(Locale(v.language));

    group(v.language, () {
      Future<void> turnOn(WidgetTester tester) async {
        await tapText(tester, l.actionDriveOn);
        await pumpUntilFound(tester, find.text(l.driveSaved));
      }

      testWidgets('on, backed up at once, off again', (tester) async {
        await pump(tester, v);
        await pushRoute(tester, AppRoutes.backup);
        expect(find.text(l.driveOffBody), findsOneWidget);
        expect(drive.uploads, 0, reason: 'nothing before the driver says so');

        await turnOn(tester);
        expect(find.text(l.driveOn), findsOneWidget);
        expect(find.textContaining('driver@example.com'), findsOneWidget);
        expect(find.text(l.driveNever), findsNothing);
        expect(drive.uploads, 1);

        await tester.tap(find.text(l.actionDriveNow));
        await pumpUntil(tester, () => drive.uploads == 2);
        await pumpUntil(
          tester,
          () => find.text(l.driveWorking).evaluate().isEmpty,
        );

        // Turned off, the copies stay unless asked otherwise.
        await tester.tap(find.text(l.actionTurnOff));
        await tester.pumpAndSettle();
        await tester.tap(find.text(l.actionDriveOffKeep));
        await pumpUntilFound(tester, find.text(l.driveTurnedOff));
        expect(find.text(l.actionDriveOn), findsOneWidget);
        expect(
          await tester.runAsync(() => drive.list()),
          hasLength(greaterThan(0)),
        );
      });

      testWidgets('delete the copies', (tester) async {
        await pump(tester, v);
        await pushRoute(tester, AppRoutes.backup);
        await turnOn(tester);
        await tester.tap(find.text(l.actionTurnOff));
        await tester.pumpAndSettle();
        await tester.tap(find.text(l.actionCancel));
        await tester.pumpAndSettle();
        expect(find.text(l.driveOn), findsOneWidget);

        await tester.tap(find.text(l.actionTurnOff));
        await tester.pumpAndSettle();
        await tester.tap(find.text(l.actionDriveOffDelete));
        await pumpUntilFound(tester, find.text(l.driveCopiesDeleted));
        expect(Directory('${root.path}/drive').listSync(), isEmpty);
      });

      testWidgets('closing Google’s screen changes nothing', (tester) async {
        drive.agrees = false;
        await pump(tester, v);
        await pushRoute(tester, AppRoutes.backup);
        await tester.tap(find.text(l.actionDriveOn));
        await tester.pump();
        await pumpUntil(
          tester,
          () => find.text(l.driveWorking).evaluate().isEmpty,
        );
        expect(find.byType(AlertDialog), findsNothing);
        expect(find.text(l.actionDriveOn), findsOneWidget);
      });

      testWidgets('each problem is explained, and nothing changed', (
        tester,
      ) async {
        await pump(tester, v);
        await pushRoute(tester, AppRoutes.backup);
        for (final (problem, message) in [
          (DriveProblem.noInternet, l.problemDriveInternet),
          (DriveProblem.full, l.problemDriveFull),
          (DriveProblem.failed, l.problemDriveFailed),
        ]) {
          drive.failNext = problem;
          await tester.tap(find.text(l.actionDriveOn));
          await pumpUntilFound(tester, find.text(l.driveFailedTitle));
          expect(find.text(message), findsOneWidget);
          expect(find.text(l.backupUnchanged), findsOneWidget);
          // Above the page, where Urdu has the same word for Turn off.
          await tester.tap(find.text(l.actionClose).last);
          await tester.pumpAndSettle();
        }
      });

      testWidgets('permission taken back: one button to allow it again', (
        tester,
      ) async {
        await pump(tester, v);
        await pushRoute(tester, AppRoutes.backup);
        await turnOn(tester);
        drive.connected = false;
        await tester.tap(find.text(l.actionDriveNow));
        await pumpUntilFound(tester, find.text(l.driveFailedTitle));
        expect(find.text(l.problemDrivePermission), findsOneWidget);
        // Above the page, where Urdu has the same word for Turn off.
        await tester.tap(find.text(l.actionClose).last);
        await pumpUntilFound(tester, find.text(l.driveNeedsPermission));

        await tester.tap(find.text(l.actionAllow));
        await pumpUntil(
          tester,
          () => find.text(l.driveNeedsPermission).evaluate().isEmpty,
        );
        expect(find.text(l.driveOn), findsOneWidget);
      });

      testWidgets('new phone: restored from Drive on the first step', (
        tester,
      ) async {
        await putInDrive(tester, 1);
        await pump(tester, v, seed: Seed.none, onboardingDone: false);
        await tester.tap(find.text(l.actionRestoreDrive));
        await pumpUntilFound(tester, find.text(l.restoreAskTitle));
        expect(find.textContaining('Toyota Corolla'), findsOneWidget);
        await tester.tap(find.widgetWithText(FilledButton, l.actionRestore));
        final urdu = lookupAppLocalizations(const Locale('ur'));
        await pumpUntilFound(tester, find.text(urdu.restoreDoneDrive));
        expect(find.byType(DashboardScreen), findsOneWidget);
        // The next copies go there too.
        final status = await tester.runAsync(
          () => containerOf(tester).read(driveBackupProvider).status(),
        );
        expect(status!.isOn, isTrue);
      });

      testWidgets('an account without copies says so', (tester) async {
        await pump(tester, v);
        await pushRoute(tester, AppRoutes.backup);
        await tapText(tester, l.actionRestoreDrive);
        await pumpUntilFound(tester, find.text(l.driveNoCopies));
        expect(find.text(l.restoreAskTitle), findsNothing);
      });

      testWidgets('several copies: the driver chooses', (tester) async {
        await putInDrive(tester, 2);
        await pump(tester, v);
        await pushRoute(tester, AppRoutes.backup);
        await tapText(tester, l.actionRestoreDrive);
        await pumpUntilFound(tester, find.text(l.driveCopiesTitle));
        await tester.pumpAndSettle();
        await tester.tap(find.byType(ListTile).last);
        await pumpUntilFound(tester, find.text(l.restoreAskTitle));
      });

      for (final scale in [1.0, 1.3]) {
        testWidgets('fits a small phone, text x$scale', (tester) async {
          await pump(tester, v, size: const Size(360, 640), textScale: scale);
          await pushRoute(tester, AppRoutes.backup);
          await turnOn(tester);
          await tapText(tester, l.actionTurnOff);
          await tester.pumpAndSettle();
          expect(find.text(l.driveOffAskBody), findsOneWidget);
        });
      }
    });
  }

  testWidgets('a store app without a Google project does not offer it', (
    tester,
  ) async {
    final l = lookupAppLocalizations(const Locale('en'));
    await pump(tester, goldenVariants[0], offers: false);
    await pushRoute(tester, AppRoutes.backup);
    expect(find.text(l.driveTitle), findsNothing);
    expect(find.text(l.actionRestoreDrive), findsNothing);
  });
}
