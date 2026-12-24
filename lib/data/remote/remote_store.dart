import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../../domain/remote_values.dart';
import '../repositories/settings_store.dart';

/// Brings the newest values from the internet.
abstract interface class RemoteSource {
  /// Throws when they cannot be fetched.
  Future<Map<String, String>> fetch();
}

class NoRemoteSource implements RemoteSource {
  const NoRemoteSource();

  @override
  Future<Map<String, String>> fetch() async => const {};
}

/// Keeps the last values on the phone, so that the app opens at once and also
/// works without internet.
class RemoteStore {
  RemoteStore({
    required this._source,
    required this._settings,
    required this._clock,
  });

  static const _valuesKey = 'remote.values';
  static const _fetchedKey = 'remote.fetchedAt';

  /// Prices change a few times a month at most.
  static const fetchEvery = Duration(hours: 12);

  /// After this long without internet, a price may well be wrong.
  static const keepFor = Duration(days: 30);

  final RemoteSource _source;
  final SettingsStore _settings;
  final DateTime Function() _clock;

  Future<RemoteValues> stored() async => _read(await _settings.readAll());

  RemoteValues _read(Map<String, String> settings) {
    final age = _age(settings);
    final text = settings[_valuesKey];
    if (text == null || age == null || age > keepFor) return RemoteValues.none;
    try {
      final json = jsonDecode(text) as Map<String, dynamic>;
      return RemoteValues.parse(json.cast<String, String>());
    } on Object {
      return RemoteValues.none;
    }
  }

  /// Null when never fetched. A clock that was set back counts as old.
  Duration? _age(Map<String, String> settings) {
    final at = DateTime.tryParse(settings[_fetchedKey] ?? '');
    if (at == null) return null;
    final age = _clock().toUtc().difference(at);
    return age.isNegative ? fetchEvery : age;
  }

  /// Fetches when the stored values are old. Null when nothing changed, also
  /// because there was no internet.
  Future<RemoteValues?> refresh() async {
    try {
      final age = _age(await _settings.readAll());
      if (age != null && age < fetchEvery) return null;
      final values = await _source.fetch();
      // Nothing set up yet: ask again next time.
      if (values.isEmpty) return null;
      final saved = {
        _valuesKey: jsonEncode(values),
        _fetchedKey: _clock().toUtc().toIso8601String(),
      };
      await _settings.writeAll(saved);
      return _read(saved);
    } on Object catch (error) {
      debugPrint('DriveSaathi remote values: ${error.runtimeType}');
      return null;
    }
  }
}
