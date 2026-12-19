import 'package:flutter/foundation.dart';
import 'package:workmanager/workmanager.dart';

import '../data/alerts/alert_service.dart';
import '../data/db/app_database.dart';
import '../data/repositories/settings_store.dart';
import '../domain/local_calendar.dart';
import '../platform/alerts_platform.dart';

const reminderCheckTask = 'reminderCheck';
const reminderCheckName = 'drivesaathi.reminderCheck';

/// Runs in the background once a day, even after a restart: plans the
/// date alerts again and shows km alerts that came due.
@pragma('vm:entry-point')
void reminderCheckDispatcher() {
  Workmanager().executeTask((task, input) async {
    final db = AppDatabase();
    try {
      final platform = LocalNotificationsAlerts();
      await platform.init();
      final run = await AlertService(
        db: db,
        settings: DriftSettingsStore(db),
        platform: platform,
        calendar: const DeviceCalendar(),
        clock: DateTime.now,
      ).run();
      debugPrint(
        'DriveSaathi reminder check: ${run.scheduled} planned, '
        '${run.shown} shown',
      );
      return true;
    } on Object catch (error) {
      debugPrint('DriveSaathi reminder check failed: $error');
      return false;
    } finally {
      await db.close();
    }
  });
}

/// Registers the daily check. Tests use [NoBackgroundWork].
abstract interface class BackgroundWork {
  Future<void> start();
}

class WorkmanagerBackgroundWork implements BackgroundWork {
  const WorkmanagerBackgroundWork();

  @override
  Future<void> start() async {
    await Workmanager().initialize(reminderCheckDispatcher);
    await Workmanager().registerPeriodicTask(
      reminderCheckName,
      reminderCheckTask,
      frequency: const Duration(hours: 24),
      existingWorkPolicy: ExistingPeriodicWorkPolicy.keep,
    );
  }
}

class NoBackgroundWork implements BackgroundWork {
  const NoBackgroundWork();

  @override
  Future<void> start() async {}
}
