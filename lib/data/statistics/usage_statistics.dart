import 'package:flutter/foundation.dart';

import '../../domain/country/country_profile.dart';
import '../repositories/history_repository.dart';
import '../repositories/settings_store.dart';

/// Everything the app counts. Only that it happened: never what was logged,
/// for which vehicle, or what it cost.
enum UsageEvent {
  firstLog('first_log'),
  secondFullTank('second_full_fill_up'),
  weekWithLog('week_with_log'),
  reminderCreated('reminder_created'),
  backupDone('backup_done');

  const UsageEvent(this.id);

  /// The name in Firebase. Never change one: its history would end.
  final String id;
}

/// Where statistics go.
abstract interface class StatisticsPlatform {
  Future<void> turnOn();

  /// Stops counting and forgets the number that stood for this phone.
  Future<void> turnOff();

  Future<void> count(UsageEvent event);
}

class NoStatisticsPlatform implements StatisticsPlatform {
  const NoStatisticsPlatform();

  @override
  Future<void> turnOn() async {}

  @override
  Future<void> turnOff() async {}

  @override
  Future<void> count(UsageEvent event) async {}
}

/// Counts how the app is used, if the driver allows it. Nothing here may ever
/// disturb the app: what cannot be sent is dropped.
class UsageStatistics {
  UsageStatistics({
    required this._platform,
    required this._settings,
    required this._clock,
  });

  /// Like the switch for crash reports, not part of a backup: a restore must
  /// not change what the driver decided on this phone.
  static const settingKey = 'usageStatistics';
  static const _onceKey = 'usageStatistics.counted.';
  static const _weekKey = 'usageStatistics.week';

  /// A log saved longer ago than this came from a backup.
  static const _justNow = Duration(minutes: 5);

  final StatisticsPlatform _platform;
  final SettingsStore _settings;
  final DateTime Function() _clock;

  bool? _running;
  Future<void> _last = Future.value();

  /// The driver's choice; else on, except where the law wants a yes first,
  /// and while the country is not known.
  static bool isOnFor(Map<String, String> settings, CountryProfile? country) =>
      switch (settings[settingKey]) {
        'true' => true,
        'false' => false,
        _ => country != null && !country.asksBeforeStatistics,
      };

  Future<bool> isOn(CountryProfile? country) async =>
      isOnFor(await _settings.readAll(), country);

  /// Call after the first screen, and when the country changes.
  Future<void> start(CountryProfile? country) => _quietly(() async {
    await _run(await isOn(country));
  });

  Future<void> setOn(bool value) async {
    await _settings.writeAll({settingKey: '$value'});
    await _quietly(() => _run(value));
  }

  Future<void> _run(bool on) async {
    if (_running == on) return;
    // Off and never on since the app opened: nothing is even started.
    if (!on && _running == null) return;
    _running = on;
    await (on ? _platform.turnOn() : _platform.turnOff());
  }

  Future<void> count(UsageEvent event) => _quietly(() => _count(event));

  Future<void> _count(UsageEvent event) async {
    if (_running ?? false) await _platform.count(event);
  }

  /// Looks at the logs after each change for the three events that are about
  /// habits: the first log, the second full tank, and a week with a log.
  Future<void> logsChanged(HistoryData history) => _quietly(() async {
    if (!(_running ?? false) || history.entries.isEmpty) return;
    final now = _clock().toUtc();
    final newest = history.entries
        .map((e) => e.savedAt)
        .reduce((a, b) => a.isAfter(b) ? a : b);
    if (now.difference(newest).abs() > _justNow) return;
    final settings = await _settings.readAll();

    Future<void> once(UsageEvent event) async {
      if (settings['$_onceKey${event.id}'] == 'true') return;
      await _settings.writeAll({'$_onceKey${event.id}': 'true'});
      await _count(event);
    }

    if (history.entries.length == 1) await once(UsageEvent.firstLog);
    final fullTanks = history.entries.whereType<FuelEntryRow>().where(
      (e) => e.log.isFullTank,
    );
    if (fullTanks.length == 2) await once(UsageEvent.secondFullTank);

    final week = _mondayOf(now);
    if (settings[_weekKey] != week) {
      await _settings.writeAll({_weekKey: week});
      await _count(UsageEvent.weekWithLog);
    }
  });

  static String _mondayOf(DateTime day) => DateTime.utc(
    day.year,
    day.month,
    day.day - (day.weekday - 1),
  ).toIso8601String().substring(0, 10);

  /// One after the other, so that nothing overtakes the switch.
  Future<void> _quietly(Future<void> Function() action) =>
      _last = _last.then((_) async {
        try {
          await action();
        } on Object catch (error) {
          debugPrint('DriveSaathi statistics: ${error.runtimeType}');
        }
      });
}
