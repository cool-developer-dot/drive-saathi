import 'dart:async';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../background/reminder_check.dart';
import '../data/ads/ads_platform.dart';
import '../data/crash/crash_reports.dart';
import '../data/db/app_database.dart';
import '../data/drive/drive_storage.dart';
import '../data/feedback/feedback_sender.dart';
import '../data/pro/pro_service.dart';
import '../data/repositories/settings_store.dart';
import '../features/about/licences.dart';
import '../platform/ads_platform.dart';
import '../platform/alerts_platform.dart';
import '../platform/backup_platform.dart';
import '../platform/device_channel.dart';
import '../platform/drive_platform.dart';
import '../platform/firebase_platform.dart';
import '../platform/pro_platform.dart';
import '../platform/sample_prices.dart';
import 'ad_ids.dart';
import 'app.dart';
import 'flavor.dart';
import 'providers.dart';

/// Shared start-up for every flavour.
void bootstrap(AppFlavor flavor) {
  WidgetsFlutterBinding.ensureInitialized();
  registerFontLicences();
  final database = AppDatabase();
  final crashes = CrashReports(
    platform: FirebaseCrashPlatform(const DeviceChannel()),
    settings: DriftSettingsStore(database),
  )..listen(WidgetsBinding.instance.platformDispatcher);
  // Never before the first screen, which must not wait for anything online.
  WidgetsBinding.instance.addPostFrameCallback(
    (_) => unawaited(crashes.start()),
  );
  runApp(
    ProviderScope(
      overrides: [
        appFlavorProvider.overrideWithValue(flavor),
        appDatabaseProvider.overrideWithValue(database),
        alertsPlatformProvider.overrideWithValue(LocalNotificationsAlerts()),
        backgroundWorkProvider.overrideWithValue(
          const WorkmanagerBackgroundWork(),
        ),
        backupPlatformProvider.overrideWithValue(const AndroidBackupPlatform()),
        crashReportsProvider.overrideWithValue(crashes),
        feedbackSenderProvider.overrideWith(
          (ref) => _isDevWithoutGoogle(ref)
              ? TestFeedbackSender()
              : OnlineFeedbackSender(FirestoreFeedbackStore()),
        ),
        remoteSourceProvider.overrideWith(
          (ref) => _isDevWithoutGoogle(ref)
              ? const SamplePrices()
              : const FirebaseRemoteSource(),
        ),
        statisticsPlatformProvider.overrideWithValue(
          const FirebaseStatisticsPlatform(),
        ),
        driveStorageProvider.overrideWith(
          (ref) => _isDevWithoutGoogle(ref)
              ? TestDriveStorage(
                  Directory('${Directory.systemTemp.path}/test_drive'),
                )
              : GoogleDriveStorage(),
        ),
        // The dev app is not on Google Play, so nothing can be bought there.
        proStoreProvider.overrideWithValue(
          includesDevTools ? TestProStore(owned: null) : GooglePlayProStore(),
        ),
        adsPlatformProvider.overrideWithValue(
          AdIds.inUse ? GoogleAds() : const NoAdsPlatform(),
        ),
      ],
      child: const DriveSaathiApp(),
    ),
  );
}

/// A dev app without a Firebase project keeps everything on the phone.
bool _isDevWithoutGoogle(Ref ref) =>
    includesDevTools &&
    !(ref.watch(deviceCapabilitiesProvider).value?.hasFirebase ?? false);
