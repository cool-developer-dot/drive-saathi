import 'dart:convert';
import 'dart:ui' show Locale, PlatformDispatcher;

import 'package:intl/date_symbol_data_local.dart';

import '../../app/flavor.dart';
import '../../core/format/app_formatters.dart';
import '../../core/l10n/labels.dart';
import '../../domain/alert_planner.dart';
import '../../domain/country/currency.dart';
import '../../domain/local_calendar.dart';
import '../../domain/preferences.dart';
import '../../domain/reminders.dart';
import '../../features/reminders/reminder_text.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../platform/alerts_platform.dart';
import '../db/app_database.dart';
import '../repositories/reminder_repository.dart';
import '../repositories/settings_store.dart';

/// Settings keys the alerts keep.
abstract final class AlertKeys {
  /// Whether the permission was asked for (after onboarding or the first
  /// reminder), so it is asked only once.
  static const asked = 'alerts.asked';

  /// Reminder id → due odometer already alerted, as JSON.
  static const kmAlerted = 'alerts.km';

  /// Changes when a restore replaces the data, so a check that started
  /// before it can tell.
  static const dataVersion = 'data.version';

  /// Dev builds only: the alert time of day, "HH:MM".
  static const devAlertTime = 'dev.alertTime';
}

class AlertRun {
  const AlertRun({required this.scheduled, required this.shown});

  final int scheduled;
  final int shown;
}

/// Plans every alert from the saved reminders and hands them to the phone.
/// Used by the app (on launch and after every change) and by the daily
/// background check, so both behave the same.
class AlertService {
  AlertService({
    required this.db,
    required this.settings,
    required this.platform,
    required this.calendar,
    required this.clock,
    this.deviceLocales,
  });

  final AppDatabase db;
  final SettingsStore settings;
  final AlertsPlatform platform;
  final LocalCalendar calendar;
  final DateTime Function() clock;

  /// The phone's languages, for when none was chosen in the app.
  final List<Locale> Function()? deviceLocales;

  /// Plans the date alerts again and shows any km alerts that are due.
  /// With [devPreviews], also shows the alert of every date reminder due
  /// within a week at once, for testing on a phone.
  ///
  /// The daily check runs beside the app, on its own connection. If a
  /// restore replaces the data while it runs, it starts again, so no alert
  /// from the replaced data is left waiting.
  Future<AlertRun> run({bool devPreviews = false}) async {
    // The background check runs without the app's UI, which is what
    // normally loads the month names.
    await initializeDateFormatting();
    while (true) {
      final run = await _runOnce(devPreviews: devPreviews);
      if (run != null) return run;
    }
  }

  /// Null when the data was replaced meanwhile.
  Future<AlertRun?> _runOnce({required bool devPreviews}) async {
    final values = await settings.readAll();
    final version = values[AlertKeys.dataVersion];
    Future<bool> replaced() async =>
        (await settings.readAll())[AlertKeys.dataVersion] != version;

    final texts = _Texts.of(values, deviceLocales?.call());
    final now = clock().toUtc();
    final (reminders, vehicles) = await _load();
    final time =
        (includesDevTools
            ? AlertTime.tryParse(values[AlertKeys.devAlertTime])
            : null) ??
        AlertTime.standard;

    await platform.ensureChannel(
      name: texts.l.notifChannelName,
      description: texts.l.notifChannelDescription,
    );

    // Date alerts: replace every waiting one with a fresh plan.
    await platform.cancelScheduled();
    final dated = AlertPlanner.dateAlerts(
      reminders,
      nowUtc: now,
      calendar: calendar,
      time: time,
    );
    for (final alert in dated) {
      await platform.schedule(texts.message(alert, vehicles, now, calendar));
    }

    // Km alerts: once per due odometer. While alerts are off the phone
    // would drop them, so they wait (unrecorded) until alerts are back on.
    final alerted = _decodeKm(values[AlertKeys.kmAlerted]);
    final reached = await platform.areEnabled()
        ? AlertPlanner.kmReached(
            reminders,
            odometers: {for (final v in vehicles.values) v.id: v.odometerM},
            alerted: alerted,
          )
        : const <PlannedAlert>[];
    if (await replaced()) return null;
    for (final alert in reached) {
      await platform.show(texts.message(alert, vehicles, now, calendar));
      alerted[alert.reminder.id] = alert.reminder.dueOdometerM!;
    }
    if (reached.isNotEmpty) {
      final saved = await db.transaction(() async {
        // Takes the write lock first, so a restore is wholly before this
        // or wholly after it.
        await db.customStatement(
          'UPDATE app_settings SET setting_value = setting_value '
          'WHERE setting_key = ?',
          [AlertKeys.kmAlerted],
        );
        if (await replaced()) return false;
        await settings.writeAll({AlertKeys.kmAlerted: jsonEncode(alerted)});
        return true;
      });
      if (!saved) return null;
    }

    var shown = reached.length;
    if (devPreviews) {
      final previews = AlertPlanner.upcomingDatePreviews(
        reminders,
        nowUtc: now,
        calendar: calendar,
      );
      for (final alert in previews) {
        await platform.show(texts.message(alert, vehicles, now, calendar));
      }
      shown += previews.length;
    }
    return AlertRun(scheduled: dated.length, shown: shown);
  }

  /// Live reminders of live vehicles, and those vehicles by id.
  Future<(List<ReminderInfo>, Map<String, Vehicle>)> _load() async {
    final vehicles = {
      for (final v in await (db.select(
        db.vehicles,
      )..where((v) => v.deletedAt.isNull())).get())
        v.id: v,
    };
    final reminders = [
      for (final r in await ReminderRepository(db).all())
        if (vehicles.containsKey(r.vehicleId)) r.info,
    ];
    return (reminders, vehicles);
  }

  static Map<String, int> _decodeKm(String? json) {
    if (json == null) return {};
    try {
      return (jsonDecode(json) as Map<String, dynamic>).map(
        (k, v) => MapEntry(k, (v as num).toInt()),
      );
    } on FormatException {
      return {};
    }
  }
}

/// The alert texts in the driver's language and units.
class _Texts {
  _Texts(this.l, this.f);

  factory _Texts.of(Map<String, String> values, List<Locale>? device) {
    final prefs = AppPreferences.fromMap(values);
    const supported = ['en', 'ur', 'ar'];
    final language =
        [
          prefs.languageCode,
          ...?device?.map((l) => l.languageCode),
          ...PlatformDispatcher.instance.locales.map((l) => l.languageCode),
        ].firstWhere(
          (code) => code != null && supported.contains(code),
          orElse: () => 'en',
        )!;
    final l = lookupAppLocalizations(Locale(language));
    final f = AppFormatters(
      languageCode: language,
      currency: CurrencyInfo.of(prefs.currencyCode),
      distanceUnit: prefs.distanceUnit,
      efficiencyUnit: prefs.efficiencyUnit,
      digitStyle: prefs.digitStyle,
    );
    return _Texts(l, f);
  }

  final AppLocalizations l;
  final AppFormatters f;

  AlertMessage message(
    PlannedAlert alert,
    Map<String, Vehicle> vehicles,
    DateTime nowUtc,
    LocalCalendar calendar,
  ) {
    final r = alert.reminder;
    final vehicle = vehicles[r.vehicleId];
    final name = '\u2068${vehicle?.name ?? ''}\u2069';
    final title = l.reminderTitle(r);
    final unit = l.distanceShort(f.distanceUnit);
    if (alert.kind == AlertKind.kmReached) {
      return AlertMessage(
        id: alert.id,
        title: l.alertKmTitle(title),
        body: l.alertKmBody(
          name,
          f.distance(vehicle?.odometerM ?? r.dueOdometerM!, unitLabel: unit),
        ),
        reminderId: r.id,
      );
    }
    final due = r.dueDate!;
    final thisYear = calendar.wallClock(nowUtc).year == due.year;
    final date = thisYear ? f.dayMonth(due) : f.fullDate(due);
    return AlertMessage(
      id: alert.id,
      title: f.digits(l.alertDueInDays(title, alert.daysBefore)),
      body: l.alertDateBody(name, date),
      reminderId: r.id,
      atUtc: alert.atUtc,
    );
  }
}
