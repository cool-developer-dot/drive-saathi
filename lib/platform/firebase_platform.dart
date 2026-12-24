import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:firebase_remote_config/firebase_remote_config.dart';

import '../app/flavor.dart';
import '../data/crash/crash_reports.dart';
import '../data/feedback/feedback_sender.dart';
import '../data/remote/remote_store.dart';
import '../data/statistics/usage_statistics.dart';
import '../domain/clean_error.dart';
import '../domain/remote_values.dart';
import 'device_channel.dart';

// The only file that touches Firebase.
//
// Firebase does not start with the app: the manifest leaves out its automatic
// start. It starts here, after the first screen and only for something that
// needs it, so the app opens and works the same when Google cannot be reached.
//
// Which project it talks to comes from google-services.json, one for the dev
// app and one for the store app. Without that file starting fails: crash
// reports and statistics stay silent, there are no fuel prices, and feedback
// says it was not sent.

Future<void>? _started;

Future<void> _start() async {
  try {
    await (_started ??= Firebase.initializeApp());
  } on Object {
    _started = null;
    rethrow;
  }
}

class FirebaseCrashPlatform implements CrashPlatform {
  FirebaseCrashPlatform(this._device);

  final DeviceChannel _device;

  @override
  Future<void> turnOn() async {
    await _start();
    final crashlytics = FirebaseCrashlytics.instance;
    // First of all, so that no crash of Android's side is kept uncleaned.
    await _device.cleanCrashes();
    // Collecting is still off at this point if it was off before: what was
    // kept during that time is deleted, not sent.
    if (!crashlytics.isCrashlyticsCollectionEnabled) {
      await crashlytics.deleteUnsentReports();
      await crashlytics.setCrashlyticsCollectionEnabled(true);
    }
  }

  @override
  Future<void> turnOff() async {
    await _start();
    final crashlytics = FirebaseCrashlytics.instance;
    await crashlytics.setCrashlyticsCollectionEnabled(false);
    // Crashlytics deletes only if it was off when the app started.
    await _device.deleteCrashReports();
  }

  /// Leaves the next time the app starts, and only if reports are still on.
  /// "Fatal" ones would wait in a line that [turnOff] cannot empty; and these
  /// errors do not close the app.
  @override
  Future<void> send(CleanError error) => FirebaseCrashlytics.instance
      .recordError(error, error.stack, printDetails: false);
}

/// Feedback in Cloud Firestore. `firebase/firestore.rules` lets the app add a
/// message and nothing else: not read, change or delete one.
class FirestoreFeedbackStore implements FeedbackStore {
  static const _collection = 'feedback';

  /// Dev app only: a test server on this computer, as `host:port`.
  static const _testServer = includesDevTools
      ? String.fromEnvironment('FIRESTORE_TEST_SERVER')
      : '';

  FirebaseFirestore? _firestore;

  @override
  Future<void> create(String id, Map<String, Object> fields) async {
    try {
      await _start();
      await _proveRealApp();
      final firestore = _firestore = FirebaseFirestore.instance
        // Nothing is kept on the phone.
        ..settings = const Settings(persistenceEnabled: false);
      if (_testServer != '') {
        final [host, port] = _testServer.split(':');
        firestore.useFirestoreEmulator(host, int.parse(port));
      }
      // A plain write would wait silently for the internet and leave later. A
      // transaction needs the server now, or it fails.
      await firestore.runTransaction(
        (transaction) async => transaction.set(
          firestore.collection(_collection).doc(id),
          {...fields, 'sentAt': FieldValue.serverTimestamp()},
        ),
        maxAttempts: 1,
      );
    } on FirebaseException catch (error) {
      throw FeedbackNotSent(switch (error.code) {
        'unavailable' => FeedbackFailure.noInternet,
        'deadline-exceeded' || 'cancelled' => FeedbackFailure.tooSlow,
        _ => FeedbackFailure.refused,
      });
    } on Exception {
      throw const FeedbackNotSent(FeedbackFailure.refused);
    }
  }

  @override
  Future<void> close() async {
    final firestore = _firestore;
    _firestore = null;
    await firestore?.terminate();
  }

  static bool _proved = false;

  /// App Check: Google Play confirms that this is the real app. The dev app
  /// uses a debug number that is entered in the Firebase console.
  static Future<void> _proveRealApp() async {
    if (_proved) return;
    await FirebaseAppCheck.instance.activate(
      providerAndroid: includesDevTools
          ? const AndroidDebugProvider()
          : const AndroidPlayIntegrityProvider(),
    );
    // Only while sending, never in the background.
    await FirebaseAppCheck.instance.setTokenAutoRefreshEnabled(false);
    _proved = true;
  }
}

/// Fuel prices and where ads show, from Firebase Remote Config.
class FirebaseRemoteSource implements RemoteSource {
  const FirebaseRemoteSource();

  @override
  Future<Map<String, String>> fetch() async {
    await _start();
    final config = FirebaseRemoteConfig.instance;
    await config.setConfigSettings(
      RemoteConfigSettings(
        fetchTimeout: const Duration(seconds: 20),
        // The app itself decides how often to ask.
        minimumFetchInterval: Duration.zero,
      ),
    );
    await config.fetchAndActivate();
    return {
      for (final key in const [RemoteValues.fuelPricesKey, RemoteValues.adsKey])
        if (config.getString(key) case final text when text.isNotEmpty)
          key: text,
    };
  }
}

/// Counts in Firebase Analytics. The manifest keeps it off until [turnOn],
/// and keeps the phone's advertising ID out of it for good.
class FirebaseStatisticsPlatform implements StatisticsPlatform {
  const FirebaseStatisticsPlatform();

  @override
  Future<void> turnOn() async {
    await _start();
    final analytics = FirebaseAnalytics.instance;
    // Only to count: never for ads, whatever the ads consent says.
    await analytics.setConsent(
      analyticsStorageConsentGranted: true,
      adStorageConsentGranted: false,
      adUserDataConsentGranted: false,
      adPersonalizationSignalsConsentGranted: false,
    );
    await analytics.setAnalyticsCollectionEnabled(true);
  }

  @override
  Future<void> turnOff() async {
    await _start();
    final analytics = FirebaseAnalytics.instance;
    await analytics.setAnalyticsCollectionEnabled(false);
    await analytics.resetAnalyticsData();
  }

  @override
  Future<void> count(UsageEvent event) =>
      FirebaseAnalytics.instance.logEvent(name: event.id);
}
