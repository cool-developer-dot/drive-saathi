import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../background/reminder_check.dart';
import '../data/db/app_database.dart';
import '../features/about/licences.dart';
import '../platform/alerts_platform.dart';
import '../platform/backup_platform.dart';
import 'app.dart';
import 'flavor.dart';
import 'providers.dart';

/// Shared start-up for every flavour.
void bootstrap(AppFlavor flavor) {
  WidgetsFlutterBinding.ensureInitialized();
  registerFontLicences();
  final database = AppDatabase();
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
      ],
      child: const DriveSaathiApp(),
    ),
  );
}
