import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../data/statistics/usage_statistics.dart';

final onlineStartProvider = Provider<OnlineStart>(OnlineStart.new);

/// Everything that needs the internet. It starts once, after onboarding and
/// after the first screen, and never holds the app up: without internet each
/// part simply does nothing.
class OnlineStart {
  OnlineStart(this._ref);

  final Ref _ref;
  bool _started = false;

  Future<void> run() async {
    if (_started) return;
    _started = true;
    // Tells whether this build knows a Firebase project.
    await _ref.read(deviceCapabilitiesProvider.future);
    unawaited(_ref.read(remoteValuesProvider.notifier).refresh());
    _countUsage();
    unawaited(_backUpToDrive());
    // Whoever has Pro is never asked about ads.
    await _ref.read(hasProProvider.notifier).start();
    await _ref.read(adsProvider.notifier).start();
  }

  void _countUsage() {
    final statistics = _ref.read(usageStatisticsProvider);
    _ref
      ..listen(
        knownCountryProvider,
        (_, country) => statistics.start(country),
        fireImmediately: true,
      )
      ..listen(historyProvider, (_, history) {
        if (history.value case final value?) statistics.logsChanged(value);
      });
  }

  /// The daily check does this too, but some phones never let it run.
  Future<void> _backUpToDrive() async {
    if (!await _ref.read(driveBackupProvider).runIfDue()) return;
    _ref
      ..invalidate(driveStatusProvider)
      ..invalidate(backupStatusProvider);
    await _ref.read(usageStatisticsProvider).count(UsageEvent.backupDone);
  }
}
