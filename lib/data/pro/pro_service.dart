import 'dart:async';

import 'package:flutter/foundation.dart';

import '../repositories/settings_store.dart';

/// What happened to a purchase.
enum ProEvent {
  bought,

  /// To be paid later, for example with cash in a shop.
  pending,
  cancelled,
  failed,
}

/// Google Play's shop, for the one thing the app sells.
abstract interface class ProStore {
  /// True when nothing is really sold; the page then says so.
  bool get isTest;

  /// The price as Play writes it for this driver, such as "Rs 999". Null when
  /// Play cannot sell it now.
  Future<String?> price();

  /// Opens Google Play's own payment screen, where everything about money
  /// happens. False when it did not open.
  Future<bool> buy();

  /// Whether this Google account has Pro; null when Play does not answer.
  Future<bool?> owns();

  /// Also tells about a purchase that was paid after the app was closed.
  Stream<ProEvent> get events;
}

/// Sells nothing. For tests and for the dev app, which is not on Google Play.
class TestProStore implements ProStore {
  TestProStore({
    this.priceText = 'Rs 999',
    this.answer = ProEvent.bought,
    this.owned = false,
  });

  String? priceText;

  /// What "paying" does; null leaves the payment screen open.
  ProEvent? answer;

  /// What Play says about this account; null when it cannot be reached.
  bool? owned;
  int asked = 0;

  @override
  bool get isTest => true;

  final _events = StreamController<ProEvent>.broadcast();

  void happen(ProEvent event) {
    if (event == ProEvent.bought) owned = true;
    _events.add(event);
  }

  @override
  Future<String?> price() async => priceText;

  @override
  Future<bool> buy() async {
    if (priceText == null) return false;
    if (answer case final event?) happen(event);
    return true;
  }

  @override
  Future<bool?> owns() async {
    asked++;
    return owned;
  }

  @override
  Stream<ProEvent> get events => _events.stream;
}

/// Remembers on the phone whether Pro was bought, so that it also works
/// without internet. Google Play has the last word when it can be reached: a
/// purchase that was paid back ends Pro.
class ProService {
  ProService({required this._store, required this._settings});

  /// Not part of a backup: Pro belongs to the Google account.
  static const settingKey = 'pro.owned';

  final ProStore _store;
  final SettingsStore _settings;

  Future<bool> stored() async =>
      (await _settings.readAll())[settingKey] == 'true';

  Future<void> remember(bool owned) =>
      _settings.writeAll({settingKey: '$owned'});

  /// Asks Google Play. Null when it does not answer; nothing changes then.
  Future<bool?> check() async {
    try {
      final owned = await _store.owns().timeout(const Duration(seconds: 20));
      if (owned != null) await remember(owned);
      return owned;
    } on Object catch (error) {
      debugPrint('DriveSaathi Pro: ${error.runtimeType}');
      return null;
    }
  }
}
