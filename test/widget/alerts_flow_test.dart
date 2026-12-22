import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drive_saathi/app/providers.dart';
import 'package:drive_saathi/app/routes.dart';
import 'package:drive_saathi/data/alerts/alert_service.dart';
import 'package:drive_saathi/data/db/app_database.dart';
import 'package:drive_saathi/domain/enums.dart';
import 'package:drive_saathi/domain/units.dart';
import 'package:drive_saathi/features/reminders/reminder_form_screen.dart';
import 'package:drive_saathi/features/reminders/reminders_screen.dart';
import 'package:drive_saathi/l10n/gen/app_localizations.dart';
import 'package:drive_saathi/platform/alerts_platform.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/app_pump.dart';
import '../helpers/sample_data.dart';

final _languages = [goldenVariants[0], goldenVariants[2], goldenVariants[3]];

Future<T> _read<T>(WidgetTester tester, Future<T> Function() query) async =>
    (await tester.runAsync(query)) as T;

Future<void> _tapText(WidgetTester tester, String text) async {
  final finder = find.text(text).last;
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<String> _reminderId(
  WidgetTester tester,
  AppDatabase db,
  ReminderKind kind,
) async => (await _read(
  tester,
  () => (db.select(
    db.reminders,
  )..where((r) => r.kind.equalsValue(kind) & r.deletedAt.isNull())).get(),
)).first.id;

Future<Map<String, String>> _settings(WidgetTester tester) => _read(
  tester,
  () =>
      ProviderScope.containerOf(tester.element(find.byType(Navigator).first))
          .read(settingsStoreProvider)
          .readAll(),
);

void main() {
  for (final v in _languages) {
    final l = lookupAppLocalizations(Locale(v.language));

    group(v.name, () {
      testWidgets('alerts refused: banner with a button to the setting, '
          'and the list keeps working', (tester) async {
        final alerts = FakeAlerts(enabled: false);
        await pumpAppWithData(
          tester,
          v.preferences.copyWith(),
          seed: Seed.logs,
          extra: [alertsPlatformProvider.overrideWithValue(alerts)],
        );
        await goRoute(tester, AppRoutes.reminders);

        expect(find.text(l.notifOffBanner), findsOneWidget);
        expect(find.byType(ReminderRow), findsNothing);

        // The phone still says no: the button opens the app's setting.
        await _tapText(tester, l.actionTurnOn);
        expect(alerts.permissionRequests, 1);
        expect(alerts.settingsOpened, 1);
        expect(find.text(l.notifOffBanner), findsOneWidget);

        // Turned on in the setting, then back in the app: the banner goes.
        alerts.enabled = true;
        tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.inactive,
        );
        tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.resumed,
        );
        await tester.pumpAndSettle();
        expect(find.text(l.notifOffBanner), findsNothing);
      });

      testWidgets('asks once after onboarding when reminders were suggested', (
        tester,
      ) async {
        final alerts = FakeAlerts(enabled: false, grantOnRequest: true);
        await pumpAppWithData(
          tester,
          v.preferences,
          seed: Seed.full,
          extra: [alertsPlatformProvider.overrideWithValue(alerts)],
        );
        expect(find.text(l.notifAskTitle), findsOneWidget);
        // The days are in the user's own digits.
        final seven = v.preferences.digitStyle == DigitStyle.arabicIndic
            ? '٧'
            : '7';
        expect(
          find.text(l.notifAskBody.replaceAll('7', seven)),
          findsOneWidget,
        );

        await _tapText(tester, l.actionAllow);
        expect(alerts.permissionRequests, 1);
        expect(alerts.enabled, isTrue);
        expect((await _settings(tester))[AlertKeys.asked], 'true');

        await goRoute(tester, AppRoutes.reminders);
        expect(find.text(l.notifOffBanner), findsNothing);
      });
    });
  }

  final en = lookupAppLocalizations(const Locale('en'));

  testWidgets('"Not now" after onboarding: no prompt, banner on Reminders', (
    tester,
  ) async {
    final alerts = FakeAlerts(enabled: false);
    await pumpAppWithData(
      tester,
      goldenVariants[0].preferences,
      seed: Seed.full,
      extra: [alertsPlatformProvider.overrideWithValue(alerts)],
    );
    await _tapText(tester, en.actionNotNow);
    expect(alerts.permissionRequests, 0);
    await goRoute(tester, AppRoutes.reminders);
    expect(find.text(en.notifOffBanner), findsOneWidget);
    expect(find.byType(ReminderRow), findsWidgets);
  });

  testWidgets('no reminders after onboarding: asks when the first is saved', (
    tester,
  ) async {
    final alerts = FakeAlerts(enabled: false, grantOnRequest: true);
    await pumpAppWithData(
      tester,
      goldenVariants[0].preferences,
      seed: Seed.logs,
      extra: [alertsPlatformProvider.overrideWithValue(alerts)],
    );
    expect(find.text(en.notifAskTitle), findsNothing);

    await pushRoute(tester, '${AppRoutes.addReminder}?vehicle=$cityId');
    await _tapText(tester, en.actionSave);
    expect(find.text(en.notifAskTitle), findsOneWidget);
    await _tapText(tester, en.actionAllow);
    expect(alerts.permissionRequests, 1);

    expect(find.byType(ReminderFormScreen), findsNothing);

    // Asked once only. (Wait for the "saved" message to go first.)
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    alerts.enabled = false;
    await pushRoute(tester, '${AppRoutes.addReminder}?vehicle=$cityId');
    await _tapText(tester, en.actionSave);
    expect(find.text(en.notifAskTitle), findsNothing);
    expect(find.byType(ReminderFormScreen), findsNothing);
    expect(alerts.permissionRequests, 1);
    final saved = await _read(
      tester,
      () => ProviderScope.containerOf(
        tester.element(find.byType(Navigator).first),
      ).read(reminderRepositoryProvider).all(),
    );
    expect(saved, hasLength(2));
  });

  testWidgets('alerts are planned on launch and again after a change', (
    tester,
  ) async {
    final alerts = FakeAlerts();
    final db = await pumpAppWithData(
      tester,
      goldenVariants[0].preferences,
      seed: Seed.full,
      extra: [alertsPlatformProvider.overrideWithValue(alerts)],
    );
    // Service (20 Feb) and Wash and wax (30 Dec) each get 7-day and 1-day
    // alerts; insurance is already overdue.
    expect(alerts.scheduled, hasLength(4));
    expect(alerts.channelName, en.notifChannelName);

    final wash = await _reminderId(tester, db, ReminderKind.custom);
    await _read(
      tester,
      () => (db.update(db.reminders)..where((r) => r.id.equals(wash))).write(
        const RemindersCompanion(isEnabled: Value(false)),
      ),
    );
    await tester.pumpAndSettle();
    expect(alerts.scheduled, hasLength(2));
    expect(alerts.scheduled.values.any((m) => m.reminderId == wash), isFalse);
  });

  testWidgets('the odometer reaching a km reminder shows its alert', (
    tester,
  ) async {
    final alerts = FakeAlerts();
    final db = await pumpAppWithData(
      tester,
      goldenVariants[0].preferences,
      seed: Seed.full,
      extra: [alertsPlatformProvider.overrideWithValue(alerts)],
    );
    expect(alerts.shown, isEmpty);
    await _read(
      tester,
      () => (db.update(db.vehicles)..where((v) => v.id.equals(cityId))).write(
        const VehiclesCompanion(odometerM: Value(42800 * 1000)),
      ),
    );
    await tester.pumpAndSettle();
    expect(alerts.shown.single.title, 'Oil change is due now');
  });

  testWidgets('tapping an alert opens its reminder', (tester) async {
    final alerts = FakeAlerts();
    final db = await pumpAppWithData(
      tester,
      goldenVariants[0].preferences,
      seed: Seed.full,
      extra: [alertsPlatformProvider.overrideWithValue(alerts)],
    );
    final wash = await _reminderId(tester, db, ReminderKind.custom);

    alerts.tap(wash);
    await tester.pumpAndSettle();
    expect(find.byType(RemindersScreen), findsOneWidget);
    expect(find.text(en.actionMarkDone), findsOneWidget);
    expect(find.text('Wash and wax'), findsWidgets);

    // Closed, then the same alert tapped again: it opens again.
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();
    expect(find.text(en.actionMarkDone), findsNothing);
    alerts.tap(wash);
    await tester.pumpAndSettle();
    expect(find.text(en.actionMarkDone), findsOneWidget);
  });

  testWidgets('an alert that started the app opens its reminder', (
    tester,
  ) async {
    final alerts = _LaunchedBy(tester, ReminderKind.oilChange);
    await pumpAppWithData(
      tester,
      goldenVariants[0].preferences,
      seed: Seed.full,
      extra: [alertsPlatformProvider.overrideWithValue(alerts)],
    );
    expect(find.byType(RemindersScreen), findsOneWidget);
    expect(find.text('Oil change'), findsWidgets);
    expect(find.text(en.actionEdit), findsOneWidget);
  });
}

/// Says the app was opened by the alert of the first reminder of [kind].
class _LaunchedBy extends FakeAlerts {
  _LaunchedBy(this.tester, this.kind);

  final WidgetTester tester;
  final ReminderKind kind;

  @override
  Future<String?> launchReminderId() async {
    final db = ProviderScope.containerOf(
      tester.element(find.byType(Navigator).first),
    ).read(appDatabaseProvider);
    final rows = await (db.select(
      db.reminders,
    )..where((r) => r.kind.equalsValue(kind))).get();
    return rows.first.id;
  }
}
