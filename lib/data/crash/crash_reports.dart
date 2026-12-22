import 'package:drift/native.dart' show SqliteException;
// The database runs on its own thread, which wraps its errors in this.
// ignore: experimental_member_use
import 'package:drift/remote.dart' show DriftRemoteException;
import 'package:flutter/foundation.dart';

import '../../domain/clean_error.dart';
import '../repositories/settings_store.dart';

/// Where crash reports go.
abstract interface class CrashPlatform {
  /// Starts sending. Reports left from a time when it was off are deleted.
  Future<void> turnOn();

  /// Stops sending, and deletes what was not sent yet.
  Future<void> turnOff();

  Future<void> send(CleanError error);
}

class NoCrashPlatform implements CrashPlatform {
  const NoCrashPlatform();

  @override
  Future<void> turnOn() async {}

  @override
  Future<void> turnOff() async {}

  @override
  Future<void> send(CleanError error) async {}
}

/// Tells us where the app failed, if the driver allows it. Everything is
/// cleaned here, before any other code sees it, and nothing here may ever
/// disturb the app: a report that cannot be sent is dropped.
class CrashReports {
  CrashReports({required this._platform, required this._settings});

  /// Not one of the preferences on purpose: a restored backup must not change
  /// what the driver decided on this phone.
  static const settingKey = 'crashReports';

  /// The same fault can repeat many times a second.
  static const maxPerRun = 10;

  final CrashPlatform _platform;
  final SettingsStore _settings;

  /// Null until the stored choice was read.
  bool? _isOn;
  int _count = 0;
  final _waiting = <CleanError>[];
  Future<void> _last = Future.value();

  /// Reads the driver's choice. On unless it was switched off.
  Future<bool> isOn() async =>
      _isOn ?? (await _settings.readAll())[settingKey] != 'false';

  /// Call after the first screen is drawn, so that it never waits for this.
  Future<void> start() async {
    final bool stored;
    try {
      stored = await isOn();
    } on Object {
      // The choice is unknown, so nothing may be sent.
      _isOn ??= false;
      _waiting.clear();
      return;
    }
    // The driver may have used the switch in the meantime.
    if (_isOn != null) return;
    _isOn = stored;
    if (stored) {
      await _quietly(_platform.turnOn);
      final waiting = [..._waiting];
      _waiting.clear();
      waiting.forEach(_send);
    } else {
      // Nothing is even started when reports are off.
      _waiting.clear();
    }
    await _last;
  }

  /// Works at once: from this line on, nothing more is sent.
  Future<void> setOn(bool value) async {
    _isOn = value;
    _waiting.clear();
    await _settings.writeAll({settingKey: '$value'});
    await _quietly(value ? _platform.turnOn : _platform.turnOff);
  }

  void record(Object error, StackTrace? stack, {String? library}) {
    if (_isOn == false || _count >= maxPerRun) return;
    _count++;
    final cause = _rootCause(error);
    final clean = CleanError.of(
      cause,
      stack,
      code: cause is SqliteException ? cause.extendedResultCode : null,
      library: library,
    );
    if (_isOn == null) {
      _waiting.add(clean);
    } else {
      _send(clean);
    }
  }

  void _send(CleanError error) => _quietly(() async {
    if (_isOn ?? false) await _platform.send(error);
  });

  /// One after the other, so that a report never overtakes the switch.
  Future<void> _quietly(Future<void> Function() action) =>
      _last = _last.then((_) async {
        try {
          await action();
        } on Object catch (error) {
          debugPrint('DriveSaathi crash reports: ${error.runtimeType}');
        }
      });

  static Object _rootCause(Object error) =>
      error is DriftRemoteException ? _rootCause(error.remoteCause) : error;

  /// Listens to every error nobody caught, and still prints it as before.
  void listen(PlatformDispatcher dispatcher) {
    final present = FlutterError.onError;
    FlutterError.onError = (details) {
      present?.call(details);
      record(details.exception, details.stack, library: details.library);
    };
    dispatcher.onError = (error, stack) {
      record(error, stack);
      return false;
    };
  }
}
