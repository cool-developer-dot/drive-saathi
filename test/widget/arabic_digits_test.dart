import 'package:drive_saathi/app/flavor.dart';
import 'package:drive_saathi/app/providers.dart';
import 'package:drive_saathi/app/routes.dart';
import 'package:drive_saathi/core/l10n/calendar_words.dart';
import 'package:drive_saathi/domain/units.dart';
import 'package:drive_saathi/l10n/gen/app_localizations.dart';
import 'package:drive_saathi/platform/alerts_platform.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/app_pump.dart';
import '../helpers/sample_data.dart';

/// With Arabic digits chosen, no sentence on any screen falls back to
/// Western digits, also not in the calendar.
void main() {
  final arabic = goldenVariants[3];
  final l = lookupAppLocalizations(const Locale('ar'));
  // Names, plates and the digit setting itself.
  final fixed = RegExp(r'LEA-1234|LEB-786|CD 70|\(123\)');

  void expectArabicDigits(WidgetTester tester, String screen) {
    final texts = tester
        .widgetList<RichText>(find.byType(RichText))
        .map((t) => t.text.toPlainText())
        // What stands in a text box is drawn separately.
        .followedBy(
          tester
              .widgetList<EditableText>(find.byType(EditableText))
              .map((t) => t.controller.text),
        );
    expect(texts, isNotEmpty);
    for (final text in texts) {
      expect(
        text.replaceAll(fixed, ''),
        isNot(matches(RegExp('[0-9]'))),
        reason: screen,
      );
    }
  }

  testWidgets('every screen', (tester) async {
    await pumpAppWithData(
      tester,
      arabic.preferences,
      seed: Seed.full,
      size: const Size(360, 4000),
      extra: [
        appFlavorProvider.overrideWithValue(AppFlavor.dev),
        alertsPlatformProvider.overrideWithValue(FakeAlerts(enabled: false)),
      ],
    );
    expect(find.text(l.notifAskTitle), findsOneWidget);
    expectArabicDigits(tester, 'alerts question');
    await tester.tap(find.text(l.actionNotNow));
    await tester.pumpAndSettle();

    for (final tab in [
      AppRoutes.home,
      AppRoutes.history,
      AppRoutes.reports,
      AppRoutes.reminders,
    ]) {
      await goRoute(tester, tab);
      expectArabicDigits(tester, tab);
    }
    for (final page in [
      AppRoutes.addFuel,
      AppRoutes.addExpense,
      AppRoutes.addService,
      AppRoutes.addOdometer,
      AppRoutes.addReminder,
      AppRoutes.vehicles,
      AppRoutes.addVehicle,
      AppRoutes.edit(AppRoutes.editVehicle, cityId),
      AppRoutes.settings,
      AppRoutes.backup,
      AppRoutes.feedback,
    ]) {
      await pushRoute(tester, page);
      expectArabicDigits(tester, page);
    }
    await pushRoute(tester, AppRoutes.addExpense);
    await tester.tap(find.text(l.fieldDate));
    await tester.pumpAndSettle();
    expect(find.byType(DatePickerDialog), findsOneWidget);
    expectArabicDigits(tester, 'calendar');
  });

  testWidgets('saving a vehicle unchanged keeps its reading', (tester) async {
    final db = await pumpAppWithData(
      tester,
      arabic.preferences,
      seed: Seed.full,
      size: const Size(360, 1100),
    );
    Future<Object?> readings() => tester.runAsync(
      () async => [
        for (final r in await db.select(db.odometerReadings).get())
          (r.id, r.odometerM),
      ].toString(),
    );
    final before = await readings();
    await pushRoute(tester, AppRoutes.edit(AppRoutes.editVehicle, cityId));
    expect(find.text('٤١٢٠٠'), findsOneWidget);
    await tester.tap(find.text(l.actionSave));
    await tester.pumpAndSettle();
    expect(find.text('٤١٢٠٠'), findsNothing);
    expect(await readings(), before);
  });

  testWidgets('first steps', (tester) async {
    await pumpAppWithData(
      tester,
      arabic.preferences,
      seed: Seed.none,
      onboardingDone: false,
    );
    expectArabicDigits(tester, 'first step');
  });

  group('calendar words', () {
    Future<MaterialLocalizations> load(String language, DigitStyle digits) =>
        CalendarWordsDelegate(digits).load(Locale(language));

    test('digits follow the setting in the title and the days', () async {
      final day = DateTime(2026, 12, 21);
      final western = await load('ar', DigitStyle.western);
      expect(western.formatDecimal(21), '21');
      expect(western.formatMediumDate(day), contains('21'));
      final own = await load('ar', DigitStyle.arabicIndic);
      expect(own.formatDecimal(21), '٢١');
      expect(own.formatMediumDate(day), contains('٢١'));
    });

    test('Urdu days have Urdu letters', () async {
      final urdu = await load('ur', DigitStyle.western);
      expect(urdu.narrowWeekdays, hasLength(7));
      expect(urdu.narrowWeekdays.join(), isNot(matches(RegExp('[A-Z]'))));
    });

    test('a typed date is read in any digits, and mistakes are not', () async {
      for (final language in ['ur', 'ar']) {
        for (final digits in DigitStyle.values) {
          final words = await load(language, digits);
          final day = DateTime(2026, 12, 21);
          for (final typed in [
            '21/12/2026',
            '٢١/١٢/٢٠٢٦',
            '۲۱/۱۲/۲۰۲۶',
            words.formatCompactDate(day),
          ]) {
            expect(words.parseCompactDate(typed), day, reason: typed);
          }
          for (final wrong in ['31/04/2026', '21/13/2026', 'x', '', null]) {
            expect(words.parseCompactDate(wrong), isNull, reason: '$wrong');
          }
        }
      }
    });
  });
}
