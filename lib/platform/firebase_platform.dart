import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';

import '../app/flavor.dart';
import '../data/crash/crash_reports.dart';
import '../data/feedback/feedback_sender.dart';
import '../domain/clean_error.dart';
import 'device_channel.dart';

// The only file that touches Firebase, and so the only way out of the phone.
//
// Firebase does not start with the app: the manifest leaves out its automatic
// start. It starts here, for the first crash report or the first feedback, so
// the app opens and works the same when Google cannot be reached.
//
// Which project it talks to comes from google-services.json, one for the dev
// app and one for the store app. Without that file starting fails, crash
// reports stay silent and feedback says it was not sent.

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
