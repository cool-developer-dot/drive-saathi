import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drive_saathi/app/routes.dart';
import 'package:drive_saathi/core/format/app_formatters.dart';
import 'package:drive_saathi/core/l10n/labels.dart';
import 'package:drive_saathi/data/db/app_database.dart';
import 'package:drive_saathi/domain/country/currency.dart';
import 'package:drive_saathi/domain/enums.dart';
import 'package:drive_saathi/features/reminders/reminders_screen.dart';
import 'package:drive_saathi/l10n/gen/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/app_pump.dart';
import '../helpers/sample_data.dart';

const _km = 1000;

/// The three languages, each in its own look.
final _languages = [
  goldenVariants[0], // English, Pakistan
  goldenVariants[2], // Urdu, Pakistan
  goldenVariants[3], // Arabic, UAE, Arabic digits
];

Future<T> _read<T>(WidgetTester tester, Future<T> Function() query) async =>
    (await tester.runAsync(query)) as T;

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _tapText(WidgetTester tester, String text) =>
    _tap(tester, find.text(text).last);

/// A reminder row in the list, found by its title.
Finder _row(String title) =>
    find.ancestor(of: find.text(title), matching: find.byType(ReminderRow));

Future<Reminder> _reminder(
  WidgetTester tester,
  AppDatabase db,
  ReminderKind kind, {
  String vehicle = cityId,
}) => _read(
  tester,
  () =>
      (db.select(db.reminders)..where(
            (r) =>
                r.kind.equalsValue(kind) &
                r.vehicleId.equals(vehicle) &
                r.deletedAt.isNull(),
          ))
          .getSingle(),
);

void main() {
  for (final v in _languages) {
    final l = lookupAppLocalizations(Locale(v.language));
    final f = AppFormatters(
      languageCode: v.language,
      currency: CurrencyInfo.of(v.currency),
      distanceUnit: v.preferences.distanceUnit,
      efficiencyUnit: v.preferences.efficiencyUnit,
      digitStyle: v.preferences.digitStyle,
    );
    final km = l.distanceShort(f.distanceUnit);

    group('reminders in ${v.language}', () {
      testWidgets('add an oil change by distance from the car preset', (
        tester,
      ) async {
        final db = await pumpAppWithData(
          tester,
          v.preferences,
          seed: Seed.vehicleOnly,
        );
        await goRoute(tester, AppRoutes.reminders);
        expect(find.text(l.remindersEmptyTitle), findsOneWidget);

        await _tap(tester, find.byTooltip(l.actionAddReminder));
        expect(find.text(l.addReminderTitle), findsOneWidget);
        // A car's oil every 5,000 km, from the odometer now (42,000 km).
        expect(find.text(f.number(47000)), findsOneWidget);
        expect(find.text(f.number(5000)), findsOneWidget);
        await _tapText(tester, l.actionSave);

        final saved = await _reminder(tester, db, ReminderKind.oilChange);
        expect(saved.dueOdometerM, 47000 * _km);
        expect(saved.repeatDistanceM, 5000 * _km);
        expect(saved.dueAt, isNull);
        expect(find.text(l.reminderSaved), findsOneWidget);
        expect(_row(l.reminderOilChange), findsOneWidget);
        expect(
          find.text(l.dueInDistance(f.distance(5000 * _km, unitLabel: km))),
          findsOneWidget,
        );
      });

      testWidgets('add insurance by date: due in a year, repeats yearly', (
        tester,
      ) async {
        final db = await pumpAppWithData(
          tester,
          v.preferences,
          seed: Seed.vehicleOnly,
        );
        await goRoute(tester, AppRoutes.reminders);
        await _tap(tester, find.byTooltip(l.actionAddReminder));
        await _tapText(tester, l.reminderInsurance);
        expect(find.text(l.fieldDueDate), findsOneWidget);
        expect(find.text(l.fieldDueOdometer), findsNothing);
        await _tapText(tester, l.actionSave);

        final saved = await _reminder(tester, db, ReminderKind.insurance);
        expect(saved.dueAt, DateTime.utc(2027, 12, 21));
        expect(saved.repeatDays, 365);
        expect(saved.dueOdometerM, isNull);
      });

      testWidgets('a distance reminder needs its odometer', (tester) async {
        final db = await pumpAppWithData(
          tester,
          v.preferences,
          seed: Seed.vehicleOnly,
        );
        await pushRoute(tester, AppRoutes.addReminder);
        await tester.longPress(find.byIcon(Icons.backspace_outlined));
        await tester.pumpAndSettle();
        await _tapText(tester, l.actionSave);
        expect(find.text(l.errorDueOdometer), findsOneWidget);
        final count = await _read(tester, () => db.select(db.reminders).get());
        expect(count, isEmpty);
      });

      testWidgets('edit: switch alerts off moves it to Off', (tester) async {
        final db = await pumpAppWithData(
          tester,
          v.preferences,
          seed: Seed.full,
        );
        await goRoute(tester, AppRoutes.reminders);
        await _tap(tester, _row('Wash and wax'));
        await _tapText(tester, l.actionEdit);
        expect(find.text(l.editReminderTitle), findsOneWidget);
        expect(find.text('Wash and wax'), findsOneWidget);
        await _tapText(tester, l.repeatEveryYear);
        await _tap(tester, find.byType(Switch));
        await _tapText(tester, l.actionSave);

        final edited = await _reminder(tester, db, ReminderKind.custom);
        expect(edited.isEnabled, isFalse);
        expect(edited.repeatDays, 365);
        expect(edited.dueAt, DateTime.utc(2026, 12, 30));
        expect(edited.customTitle, 'Wash and wax');
        expect(find.text(l.stageOff), findsOneWidget);
      });

      testWidgets('done: the next oil change counts from now, Undo restores', (
        tester,
      ) async {
        final db = await pumpAppWithData(
          tester,
          v.preferences,
          seed: Seed.full,
        );
        await goRoute(tester, AppRoutes.reminders);
        await _tap(tester, _row(l.reminderOilChange).first);
        await _tapText(tester, l.actionMarkDone);
        // Prefilled with the odometer now; the next one 5,000 km later.
        expect(find.text(f.number(42600)), findsOneWidget);
        expect(
          find.text(l.dueAtOdometer(f.distance(47600 * _km, unitLabel: km))),
          findsOneWidget,
        );
        await _tapText(tester, l.actionSave);

        var oil = await _reminder(tester, db, ReminderKind.oilChange);
        expect(oil.lastDoneAt, DateTime.utc(2026, 12, 21));
        expect(oil.lastDoneOdometerM, 42600 * _km);
        expect(oil.dueOdometerM, 47600 * _km);
        expect(find.text(l.reminderMarkedDone), findsOneWidget);

        await _tapText(tester, l.actionUndo);
        oil = await _reminder(tester, db, ReminderKind.oilChange);
        expect(oil.dueOdometerM, 42800 * _km);
        expect(oil.lastDoneAt, isNull);
        expect(oil.lastDoneOdometerM, 37800 * _km);
      });

      testWidgets('an onboarding reminder asks for its date', (tester) async {
        final db = await pumpAppWithData(
          tester,
          v.preferences,
          seed: Seed.full,
        );
        await goRoute(tester, AppRoutes.reminders);
        await tester.scrollUntilVisible(
          find.text(l.actionSetDate),
          200,
          scrollable: find.byType(Scrollable).last,
        );
        await _tapText(tester, l.actionSetDate);
        final ok = MaterialLocalizations.of(
          tester.element(find.byType(DatePickerDialog)),
        ).okButtonLabel;
        await _tapText(tester, ok);

        final tax = await _reminder(tester, db, ReminderKind.tokenTax);
        expect(tax.dueAt, DateTime.utc(2026, 12, 21));
      });

      testWidgets('delete with Undo', (tester) async {
        final db = await pumpAppWithData(
          tester,
          v.preferences,
          seed: Seed.full,
        );
        await goRoute(tester, AppRoutes.reminders);
        await _tap(tester, _row(l.reminderInsurance));
        await _tapText(tester, l.actionDelete);
        expect(_row(l.reminderInsurance), findsNothing);
        await _tapText(tester, l.actionUndo);
        expect(_row(l.reminderInsurance), findsOneWidget);
        final rows = await _read(
          tester,
          () => (db.select(
            db.reminders,
          )..where((r) => r.deletedAt.isNull())).get(),
        );
        expect(rows, hasLength(6));
      });
    });
  }
}
