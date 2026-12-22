import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drive_saathi/app/flavor.dart';
import 'package:drive_saathi/app/providers.dart';
import 'package:drive_saathi/app/routes.dart';
import 'package:drive_saathi/core/widgets/action_tile.dart';
import 'package:drive_saathi/data/db/app_database.dart';
import 'package:drive_saathi/domain/enums.dart';
import 'package:drive_saathi/domain/plan_limits.dart';
import 'package:drive_saathi/domain/preferences.dart';
import 'package:drive_saathi/features/dashboard/dashboard_screen.dart';
import 'package:drive_saathi/features/history/history_screen.dart';
import 'package:drive_saathi/l10n/gen/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/app_pump.dart';
import '../helpers/sample_data.dart';

final en = lookupAppLocalizations(const Locale('en'));
final ar = lookupAppLocalizations(const Locale('ar'));

const pk = AppPreferences(
  languageCode: 'en',
  countryCode: 'PK',
  currencyCode: 'PKR',
);

/// Runs a database read outside the test's fake clock.
Future<T> read<T>(WidgetTester tester, Future<T> Function() query) async =>
    (await tester.runAsync(query)) as T;

Future<void> typeKeys(WidgetTester tester, String keys) async {
  for (final key in keys.split('')) {
    await tester.tap(find.text(key).last);
    await tester.pump();
  }
  await tester.pumpAndSettle();
}

/// Clears the focused keypad field with a long press on backspace.
Future<void> clearField(WidgetTester tester) async {
  await tester.longPress(find.byIcon(Icons.backspace_outlined));
  await tester.pumpAndSettle();
}

Future<void> tapText(WidgetTester tester, String text) async {
  await tester.ensureVisible(find.text(text).last);
  await tester.pumpAndSettle();
  await tester.tap(find.text(text).last);
  await tester.pumpAndSettle();
}

/// Taps a quick action in the dashboard's quick-log row.
Future<void> quick(WidgetTester tester, String action) async {
  await tester.tap(
    find.descendant(of: find.byType(QuickLogRow), matching: find.text(action)),
  );
  await tester.pumpAndSettle();
}

Future<void> save(WidgetTester tester) => tapText(tester, en.actionSave);

Future<void> undo(WidgetTester tester) async {
  await tester.tap(find.text(en.actionUndo));
  await tester.pumpAndSettle();
}

/// Hides any message left from an earlier save, as time passing would.
Future<void> clearMessages(WidgetTester tester) async {
  tester
      .state<ScaffoldMessengerState>(find.byType(ScaffoldMessenger).first)
      .clearSnackBars();
  await tester.pumpAndSettle();
}

ProviderContainer containerOf(WidgetTester tester) =>
    ProviderScope.containerOf(tester.element(find.byType(MaterialApp)));

Finder rowFor(String id) =>
    find.byWidgetPredicate((w) => w is Dismissible && w.key == ValueKey(id));

Future<void> swipe(WidgetTester tester, Finder row, double dx) async {
  await tester.drag(row, Offset(dx, 0));
  await tester.pumpAndSettle();
}

void main() {
  group('vehicles', () {
    testWidgets('adding one saves a starting reading and makes it active', (
      tester,
    ) async {
      final db = await pumpAppWithData(tester, pk);
      await pushRoute(tester, AppRoutes.vehicles);
      await tapText(tester, en.actionAddVehicle);
      expect(find.text(en.addVehicleTitle), findsOneWidget);

      await tester.enterText(
        find.widgetWithText(TextField, en.fieldVehicleName),
        'Suzuki Alto',
      );
      await tester.enterText(
        find.widgetWithText(TextField, en.fieldPlate),
        'lez-55',
      );
      await tester.enterText(
        find.widgetWithText(TextField, en.fieldOdometer),
        '15000',
      );
      await save(tester);

      expect(find.text(en.vehicleSaved), findsOneWidget);
      expect(find.text('Suzuki Alto'), findsOneWidget);
      expect(find.text('LEZ-55'), findsOneWidget);
      final alto = await read(
        tester,
        () => (db.select(
          db.vehicles,
        )..where((v) => v.name.equals('Suzuki Alto'))).getSingle(),
      );
      expect(alto.odometerM, 15000 * 1000);
      final prefs = await read(
        tester,
        () => containerOf(tester).read(preferencesProvider.future),
      );
      expect(prefs.activeVehicleId, alto.id);
      // The card of the vehicle in use says so.
      final card = find.ancestor(
        of: find.text('Suzuki Alto'),
        matching: find.byType(Row),
      );
      expect(
        find.descendant(of: card.first, matching: find.text(en.vehicleInUse)),
        findsOneWidget,
      );
    });

    testWidgets('editing renames it and corrects the starting odometer', (
      tester,
    ) async {
      final db = await pumpAppWithData(tester, pk);
      await pushRoute(tester, AppRoutes.vehicles);
      await tapText(tester, 'Honda City');
      expect(find.text(en.editVehicleTitle), findsOneWidget);
      expect(find.text('41200'), findsOneWidget);

      await tester.enterText(
        find.widgetWithText(TextField, 'Honda City'),
        'Honda City 2021',
      );
      await tester.enterText(find.widgetWithText(TextField, '41200'), '41000');
      await save(tester);

      expect(find.text('Honda City 2021'), findsOneWidget);
      final start = await read(
        tester,
        () =>
            containerOf(tester)
                .read(vehicleRepositoryProvider)
                .startingReading(cityId),
      );
      expect(start!.odometerM, 41000 * 1000);
      final city = await read(
        tester,
        () =>
            containerOf(tester)
                .read(vehicleRepositoryProvider)
                .findById(cityId),
      );
      // Later logs still set the odometer.
      expect(city!.odometerM, 42600 * 1000);
      expect(db, isNotNull);
    });

    testWidgets(
      'deleting asks first, hides its logs, and Undo brings all back',
      (tester) async {
        final db = await pumpAppWithData(tester, pk);
        Future<int> bikeLogs() => read(
          tester,
          () async =>
              (await (db.select(db.fuelLogs)..where(
                        (t) =>
                            t.vehicleId.equals(bikeId) & t.deletedAt.isNull(),
                      ))
                      .get())
                  .length,
        );
        expect(await bikeLogs(), 1);

        await pushRoute(tester, AppRoutes.vehicles);
        Future<void> openDelete() async {
          await tester.tap(find.byIcon(Icons.more_vert_rounded).last);
          await tester.pumpAndSettle();
          await tapText(tester, en.actionDelete);
        }

        await openDelete();
        expect(find.text(en.deleteVehicleTitle('Honda CD 70')), findsOneWidget);
        await tapText(tester, en.actionCancel);
        expect(find.text('Honda CD 70'), findsOneWidget);

        await openDelete();
        await tester.tap(
          find.descendant(
            of: find.byType(AlertDialog),
            matching: find.text(en.actionDelete),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Honda CD 70'), findsNothing);
        expect(find.text(en.vehicleDeleted), findsOneWidget);
        expect(await bikeLogs(), 0);

        await undo(tester);
        expect(find.text('Honda CD 70'), findsOneWidget);
        expect(await bikeLogs(), 1);
      },
    );

    testWidgets('the switcher changes the active vehicle and remembers it', (
      tester,
    ) async {
      await pumpAppWithData(tester, pk);
      expect(find.byType(DashboardScreen), findsOneWidget);
      await tester.tap(find.text('Honda City'));
      await tester.pumpAndSettle();
      expect(find.text(en.switchVehicleTitle), findsOneWidget);

      await tapText(tester, 'Honda CD 70');
      expect(find.text(en.switchVehicleTitle), findsNothing);
      expect(find.text('Honda CD 70'), findsOneWidget);
      final stored = await read(
        tester,
        () => containerOf(tester).read(settingsStoreProvider).readAll(),
      );
      expect(stored.values, contains(bikeId));

      // Manage vehicles is one tap from the switcher.
      await tester.tap(find.text('Honda CD 70'));
      await tester.pumpAndSettle();
      await tapText(tester, en.actionManageVehicles);
      expect(find.text(en.actionAddVehicle), findsOneWidget);
    });

    testWidgets('the free limit of 3 is built but stays off', (tester) async {
      expect(PlanLimits.freeVehicles, 3);
      expect(PlanLimits.enforceFreeVehicleLimit, isFalse);
      expect(PlanLimits.vehicleLimit, isNull);

      // Switched on with a limit of 2, the third vehicle is refused.
      await pumpAppWithData(
        tester,
        pk,
        extra: [vehicleLimitProvider.overrideWithValue(2)],
      );
      await pushRoute(tester, AppRoutes.vehicles);
      await tapText(tester, en.actionAddVehicle);
      expect(find.text(en.vehicleLimitTitle), findsOneWidget);
      expect(find.widgetWithText(TextField, en.fieldVehicleName), findsNothing);
    });

    testWidgets('with the limit off, a third vehicle opens the form', (
      tester,
    ) async {
      await pumpAppWithData(tester, pk);
      await pushRoute(tester, AppRoutes.vehicles);
      await tapText(tester, en.actionAddVehicle);
      expect(
        find.widgetWithText(TextField, en.fieldVehicleName),
        findsOneWidget,
      );
    });
  });

  group('fuel', () {
    Future<FuelLog> newestFill(WidgetTester tester, AppDatabase db) => read(
      tester,
      () =>
          (db.select(db.fuelLogs)
                ..where((t) => t.vehicleId.equals(cityId))
                ..orderBy([(t) => OrderingTerm.desc(t.filledAt)])
                ..limit(1))
              .getSingle(),
    );

    testWidgets('swiping towards the end edits; the change is saved', (
      tester,
    ) async {
      final db = await pumpAppWithData(tester, pk);
      final fill = await newestFill(tester, db);
      await goRoute(tester, AppRoutes.history);

      await swipe(tester, rowFor(fill.id), 400);
      expect(find.text(en.editFuelTitle), findsOneWidget);
      expect(find.text('10,916'), findsOneWidget);

      await clearField(tester);
      await typeKeys(tester, '11000');
      await save(tester);
      expect(find.text(en.changesSaved), findsOneWidget);

      final saved = await read(
        tester,
        () =>
            containerOf(tester)
                .read(fuelLogRepositoryProvider)
                .findById(fill.id),
      );
      expect(saved!.totalMinor, 1100000);
      // Untouched fields keep their exact values.
      expect(saved.odometerM, fill.odometerM);
      expect(saved.unitPriceMilli, fill.unitPriceMilli);
      expect(saved.filledAt, fill.filledAt);
    });

    testWidgets('one swipe towards the start deletes; Undo restores', (
      tester,
    ) async {
      final db = await pumpAppWithData(tester, pk);
      final fill = await newestFill(tester, db);
      await goRoute(tester, AppRoutes.history);

      await swipe(tester, rowFor(fill.id), -400);
      expect(rowFor(fill.id), findsNothing);
      expect(find.text(en.logDeleted), findsOneWidget);
      expect(
        await read(
          tester,
          () =>
              containerOf(tester)
                  .read(fuelLogRepositoryProvider)
                  .findById(fill.id),
        ),
        isNull,
      );

      await undo(tester);
      expect(rowFor(fill.id), findsOneWidget);
    });

    testWidgets('marking a missed fill-up removes that mileage', (
      tester,
    ) async {
      final db = await pumpAppWithData(tester, pk);
      final fill = await newestFill(tester, db);
      await goRoute(tester, AppRoutes.history);
      expect(find.textContaining('12.5\u00A0km/L'), findsNWidgets(2));

      await tester.tap(rowFor(fill.id));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text(en.missedFillTitle),
        100,
        scrollable: find.byType(Scrollable).first,
      );
      await tapText(tester, en.missedFillTitle);
      await save(tester);

      expect(find.textContaining('12.5\u00A0km/L'), findsOneWidget);
    });

    testWidgets('a lower odometer asks; Fix keeps the form, Replaced saves', (
      tester,
    ) async {
      final db = await pumpAppWithData(tester, pk);
      await pushRoute(tester, AppRoutes.addFuel);
      await typeKeys(tester, '3000');
      await tester.tap(find.text(en.fieldOdometerOptional));
      await tester.pumpAndSettle();
      // An estimate is shown until typed over.
      expect(find.text(en.estimatedLabel), findsOneWidget);
      await typeKeys(tester, '150');
      await save(tester);

      expect(find.text(en.meterLowerTitle), findsOneWidget);
      await tapText(tester, en.actionFixReading);
      expect(find.text(en.addFuelTitle), findsOneWidget);

      await save(tester);
      await tapText(tester, en.actionMeterReplaced);
      expect(find.text(en.fuelSaved), findsOneWidget);

      final city = await read(
        tester,
        () =>
            containerOf(tester)
                .read(vehicleRepositoryProvider)
                .findById(cityId),
      );
      expect(city!.odometerM, 150 * 1000);
      final resets = await read(
        tester,
        () => (db.select(
          db.odometerReadings,
        )..where((r) => r.meterReset.equals(true))).get(),
      );
      expect(resets.single.odometerM, 150 * 1000);
    });
  });

  group('expenses', () {
    testWidgets('add with category, date and note', (tester) async {
      final db = await pumpAppWithData(tester, pk);
      await quick(tester, en.quickExpense);
      expect(find.text(en.addExpenseTitle), findsOneWidget);

      await typeKeys(tester, '1500');
      await tapText(tester, en.categoryParking);
      await tapText(tester, en.dateToday);
      await tapText(tester, '15');
      await tapText(tester, 'OK');
      expect(find.text('Dec 15'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'Mall of Lahore');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      await save(tester);
      expect(find.text(en.expenseSaved), findsOneWidget);

      final parking = await read(
        tester,
        () =>
            (db.select(db.expenses)..where(
                  (e) => e.category.equalsValue(ExpenseCategory.parking),
                ))
                .getSingle(),
      );
      expect(parking.amountMinor, 150000);
      expect(parking.note, 'Mall of Lahore');
      expect(parking.odometerM, isNull);
      final day = parking.occurredAt.toLocal();
      expect((day.month, day.day), (12, 15));
    });

    testWidgets('edit, then delete with Undo', (tester) async {
      final db = await pumpAppWithData(tester, pk);
      final tax = await read(
        tester,
        () => (db.select(db.expenses)).getSingle(),
      );
      await goRoute(tester, AppRoutes.history);
      await tapText(tester, en.filterExpenses);
      await tester.tap(rowFor(tax.id));
      await tester.pumpAndSettle();
      expect(find.text(en.editExpenseTitle), findsOneWidget);
      expect(find.text('Excise office', skipOffstage: false), findsOneWidget);

      await tapText(tester, en.categoryChallan);
      await save(tester);
      expect(find.text(en.categoryChallan), findsOneWidget);

      await swipe(tester, rowFor(tax.id), -400);
      expect(find.text(en.historyNoMatchTitle), findsOneWidget);
      await undo(tester);
      expect(rowFor(tax.id), findsOneWidget);
    });

    testWidgets('names follow the country', (tester) async {
      await pumpAppWithData(
        tester,
        const AppPreferences(
          languageCode: 'en',
          countryCode: 'GB',
          currencyCode: 'GBP',
        ),
      );
      await pushRoute(tester, AppRoutes.addExpense);
      expect(find.text(en.categoryRoadTax), findsOneWidget);
      expect(find.text(en.categoryTrafficFine), findsOneWidget);
      expect(find.text(en.categoryTollPlain), findsOneWidget);
      expect(find.text(en.categoryChallan), findsNothing);
      expect(find.text(en.categoryToll), findsNothing);
    });
  });

  group('service', () {
    testWidgets('add, edit, and delete with Undo', (tester) async {
      final db = await pumpAppWithData(tester, pk);
      await quick(tester, en.quickService);
      expect(find.text(en.addServiceTitle), findsOneWidget);
      await tapText(tester, en.serviceTyres);
      await typeKeys(tester, '42700');
      await tester.tap(find.text(en.fieldCostOptional));
      await tester.pumpAndSettle();
      await typeKeys(tester, '24000');
      await save(tester);
      expect(find.text(en.serviceSaved), findsOneWidget);

      final tyres = await read(
        tester,
        () => (db.select(
          db.serviceRecords,
        )..where((s) => s.kind.equalsValue(ServiceKind.tyres))).getSingle(),
      );
      expect(tyres.odometerM, 42700 * 1000);
      expect(tyres.costMinor, 2400000);
      expect(tyres.currency, 'PKR');

      await goRoute(tester, AppRoutes.history);
      await clearMessages(tester);
      await tester.tap(rowFor(tyres.id));
      await tester.pumpAndSettle();
      expect(find.text(en.editServiceTitle), findsOneWidget);
      await tapText(tester, en.serviceBattery);
      await save(tester);
      expect(find.text(en.serviceBattery), findsOneWidget);

      await swipe(tester, rowFor(tyres.id), -400);
      expect(rowFor(tyres.id), findsNothing);
      await undo(tester);
      expect(rowFor(tyres.id), findsOneWidget);
    });
  });

  group('odometer', () {
    testWidgets('pre-filled, saved, edited and deleted with Undo', (
      tester,
    ) async {
      final db = await pumpAppWithData(tester, pk);
      await quick(tester, en.quickOdometer);
      expect(find.text(en.addOdometerTitle), findsWidgets);
      // Last reading plus the average daily distance: 0 full days since.
      expect(find.text('42,600'), findsOneWidget);
      expect(find.text(en.estimatedLabel), findsOneWidget);

      await typeKeys(tester, '42750');
      await save(tester);
      expect(find.text(en.odometerSaved), findsOneWidget);
      final reading = await read(
        tester,
        () => (db.select(
          db.odometerReadings,
        )..where((r) => r.odometerM.equals(42750 * 1000))).getSingle(),
      );
      expect(reading.meterReset, isFalse);

      await goRoute(tester, AppRoutes.history);
      await clearMessages(tester);
      await tester.tap(rowFor(reading.id));
      await tester.pumpAndSettle();
      expect(find.text(en.editOdometerTitle), findsOneWidget);
      await tester.tap(find.byIcon(Icons.backspace_outlined));
      await tester.pumpAndSettle();
      await typeKeys(tester, '8');
      await save(tester);
      final edited = await read(
        tester,
        () =>
            containerOf(tester)
                .read(odometerRepositoryProvider)
                .findById(reading.id),
      );
      expect(edited!.odometerM, 42758 * 1000);
      expect(find.textContaining('42,758'), findsOneWidget);

      await swipe(tester, rowFor(reading.id), -400);
      expect(rowFor(reading.id), findsNothing);
      await undo(tester);
      expect(rowFor(reading.id), findsOneWidget);
    });

    testWidgets('a lower reading saved as a new meter starts a new count', (
      tester,
    ) async {
      final db = await pumpAppWithData(tester, pk);
      await pushRoute(tester, AppRoutes.addOdometer);
      await typeKeys(tester, '120');
      await save(tester);
      await tapText(tester, en.actionMeterReplaced);
      expect(find.text(en.odometerSaved), findsOneWidget);

      final reset = await read(
        tester,
        () => (db.select(
          db.odometerReadings,
        )..where((r) => r.meterReset.equals(true))).getSingle(),
      );
      expect(reset.odometerM, 120 * 1000);
      final city = await read(
        tester,
        () =>
            containerOf(tester)
                .read(vehicleRepositoryProvider)
                .findById(cityId),
      );
      expect(city!.odometerM, 120 * 1000);

      await goRoute(tester, AppRoutes.history);
      expect(find.textContaining(en.meterReplacedTag), findsOneWidget);
    });
  });

  group('quick actions', () {
    final forms = {
      en.quickFuel: en.addFuelTitle,
      en.quickExpense: en.addExpenseTitle,
      en.quickService: en.addServiceTitle,
      en.quickOdometer: en.addOdometerTitle,
    };

    for (final MapEntry(key: action, value: title) in forms.entries) {
      testWidgets('$action from the + sheet opens a working form', (
        tester,
      ) async {
        await pumpAppWithData(tester, pk);
        await tester.tap(find.byTooltip(en.quickLogTitle));
        await tester.pumpAndSettle();
        await tester.tap(
          find.descendant(
            of: find.byType(BottomSheet),
            matching: find.text(action),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text(title), findsWidgets);

        // Fill what each form needs, save, and land back home.
        if (action == en.quickFuel || action == en.quickExpense) {
          await typeKeys(tester, '500');
        }
        await save(tester);
        expect(find.byType(DashboardScreen), findsOneWidget);
        expect(find.text(title), findsNothing);
      });
    }

    testWidgets('the dashboard row opens the same forms', (tester) async {
      await pumpAppWithData(tester, pk);
      for (final MapEntry(key: action, value: title) in forms.entries) {
        await tester.tap(
          find.descendant(
            of: find.byType(QuickLogRow),
            matching: find.text(action),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text(title), findsWidgets, reason: action);
        await tester.tap(find.byTooltip(en.actionClose));
        await tester.pumpAndSettle();
      }
    });
  });

  group('history', () {
    testWidgets('grouped by month, newest first', (tester) async {
      await pumpAppWithData(tester, pk);
      await goRoute(tester, AppRoutes.history);
      final december = tester.getTopLeft(find.text('December 2026'));
      final november = tester.getTopLeft(find.text('November 2026'));
      expect(december.dy, lessThan(november.dy));
      final rows = find.byType(HistoryRow);
      final first = tester.widget<HistoryRow>(rows.first);
      expect(first.entry.at, DateTime.utc(2026, 12, 20, 12));
      // The starting readings belong to the vehicles, not the log.
      expect(find.text('41,200\u00A0km'), findsNothing);
    });

    testWidgets('filters by type and by vehicle', (tester) async {
      await pumpAppWithData(tester, pk);
      await goRoute(tester, AppRoutes.history);
      expect(find.byType(HistoryRow), findsNWidgets(8));

      await tapText(tester, en.quickFuel);
      expect(find.byType(HistoryRow), findsNWidgets(5));

      await tapText(tester, en.allVehicles);
      await tapText(tester, 'Honda CD 70');
      expect(find.byType(HistoryRow), findsOneWidget);

      await tapText(tester, en.quickService);
      expect(find.text(en.historyNoMatchTitle), findsOneWidget);
      await tapText(tester, en.actionClearFilters);
      expect(find.byType(HistoryRow), findsNWidgets(8));
    });

    testWidgets('swipes are mirrored in right-to-left', (tester) async {
      final db = await pumpAppWithData(
        tester,
        const AppPreferences(
          languageCode: 'ar',
          countryCode: 'AE',
          currencyCode: 'AED',
        ),
      );
      final reading = await read(
        tester,
        () => (db.select(
          db.odometerReadings,
        )..where((r) => r.odometerM.equals(42600 * 1000))).getSingle(),
      );
      await goRoute(tester, AppRoutes.history);

      // Right to left is towards the end of an Arabic line: edit.
      await swipe(tester, rowFor(reading.id), -400);
      expect(find.text(ar.editOdometerTitle), findsOneWidget);
      await tester.tap(find.byTooltip(ar.actionClose));
      await tester.pumpAndSettle();

      // Left to right is towards the start: delete.
      await swipe(tester, rowFor(reading.id), 400);
      expect(find.text(ar.logDeleted), findsOneWidget);
      expect(rowFor(reading.id), findsNothing);
    });
  });

  testWidgets('the component gallery shows the new shared widgets', (
    tester,
  ) async {
    await pumpAppWithData(
      tester,
      pk,
      extra: [appFlavorProvider.overrideWithValue(AppFlavor.dev)],
    );
    await pushRoute(tester, AppRoutes.gallery);
    for (final title in ['Form fields', 'Vehicle type', 'Undo message']) {
      await tester.scrollUntilVisible(
        find.text(title),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text(title), findsOneWidget);
    }
    await tapText(tester, 'Show');
    expect(find.text('Fill-up deleted'), findsOneWidget);
  });

  group('empty states', () {
    testWidgets('Vehicles: one action adds the first vehicle', (tester) async {
      await pumpAppWithData(tester, pk, seed: Seed.none);
      await pushRoute(tester, AppRoutes.vehicles);
      expect(find.text(en.vehiclesEmptyTitle), findsOneWidget);
      await tapText(tester, en.actionAddVehicle);
      expect(find.text(en.addVehicleTitle), findsOneWidget);
    });

    testWidgets('History: one action logs the first fill-up', (tester) async {
      await pumpAppWithData(tester, pk, seed: Seed.vehicleOnly);
      await goRoute(tester, AppRoutes.history);
      expect(find.text(en.historyEmptyTitle), findsOneWidget);
      await tester.tap(
        find.descendant(
          of: find.byType(HistoryScreen),
          matching: find.text(en.addFuelTitle),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text(en.fieldAmountPaid), findsOneWidget);
    });

    testWidgets('a form with no vehicle offers to add one', (tester) async {
      await pumpAppWithData(tester, pk, seed: Seed.none);
      await pushRoute(tester, AppRoutes.addExpense);
      expect(find.text(en.noVehicle), findsOneWidget);
      await tapText(tester, en.actionAddVehicle);
      expect(
        find.widgetWithText(TextField, en.fieldVehicleName),
        findsOneWidget,
      );
    });
  });
}
