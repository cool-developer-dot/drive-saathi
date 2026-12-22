import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../background/reminder_check.dart';
import '../data/crash/crash_reports.dart';
import '../data/db/app_database.dart';
import '../data/feedback/feedback_sender.dart';
import '../data/repositories/settings_store.dart';
import '../features/about/licences.dart';
import '../platform/alerts_platform.dart';
import '../platform/backup_platform.dart';
import '../platform/device_channel.dart';
import '../platform/firebase_platform.dart';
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
        feedbackSenderProvider.overrideWith((ref) {
          // A dev app without a Firebase project keeps feedback to itself.
          final phone = ref.watch(deviceCapabilitiesProvider).value;
          if (includesDevTools && !(phone?.hasFirebase ?? false)) {
            return TestFeedbackSender();
          }
          return OnlineFeedbackSender(FirestoreFeedbackStore());
        }),
      ],
      child: const DriveSaathiApp(),
    ),
  );
}
