import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

/// One alert as the phone shows it.
class AlertMessage {
  const AlertMessage({
    required this.id,
    required this.title,
    required this.body,
    required this.reminderId,
    this.atUtc,
  });

  final int id;
  final String title;
  final String body;

  /// Comes back when the alert is tapped, to open this reminder.
  final String reminderId;

  /// When a scheduled alert fires; null to show at once.
  final DateTime? atUtc;

  @override
  String toString() => 'AlertMessage($id, $title, $body, at: $atUtc)';
}

/// The phone's notifications, behind an interface so tests can see what
/// would be shown without a phone.
abstract interface class AlertsPlatform {
  /// [onTap] gets the reminder id of a tapped alert.
  Future<void> init({ValueChanged<String>? onTap});

  /// The reminder id of the alert that opened the app, if one did.
  Future<String?> launchReminderId();

  Future<bool> areEnabled();

  /// Shows the system prompt (Android 13 and later). True when allowed.
  Future<bool> requestPermission();

  Future<void> openSettings();

  /// Creates the channel, or renames it after a language change.
  Future<void> ensureChannel({
    required String name,
    required String description,
  });

  /// Removes every alert waiting to fire. Alerts already shown stay.
  Future<void> cancelScheduled();

  /// Removes every alert, waiting or shown, after a restore: they were for
  /// the replaced data.
  Future<void> cancelAll();

  /// Schedules [message] for its time, inexactly: never an exact alarm.
  Future<void> schedule(AlertMessage message);

  Future<void> show(AlertMessage message);
}

const _channelId = 'reminders';

/// flutter_local_notifications on Android.
class LocalNotificationsAlerts implements AlertsPlatform {
  LocalNotificationsAlerts([FlutterLocalNotificationsPlugin? plugin])
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;

  AndroidFlutterLocalNotificationsPlugin? get _android => _plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();

  /// What the phone's settings call these alerts. [ensureChannel] sets it, in
  /// the user's language, before any alert is planned or shown.
  String _channelName = _channelId;

  NotificationDetails get _details => NotificationDetails(
    android: AndroidNotificationDetails(
      _channelId,
      _channelName,
      icon: 'ic_stat_reminder',
      importance: Importance.high,
      priority: Priority.high,
      category: AndroidNotificationCategory.reminder,
    ),
  );

  @override
  Future<void> init({ValueChanged<String>? onTap}) async {
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('ic_stat_reminder'),
      ),
      onDidReceiveNotificationResponse: (response) {
        final id = response.payload;
        if (id != null && id.isNotEmpty) onTap?.call(id);
      },
    );
  }

  @override
  Future<String?> launchReminderId() async {
    final details = await _plugin.getNotificationAppLaunchDetails();
    if (details?.didNotificationLaunchApp != true) return null;
    final id = details?.notificationResponse?.payload;
    return id == null || id.isEmpty ? null : id;
  }

  @override
  Future<bool> areEnabled() async =>
      await _android?.areNotificationsEnabled() ?? true;

  @override
  Future<bool> requestPermission() async =>
      await _android?.requestNotificationsPermission() ?? true;

  @override
  Future<void> openSettings() async => _android?.openAppNotificationSettings();

  @override
  Future<void> ensureChannel({
    required String name,
    required String description,
  }) async {
    _channelName = name;
    await _android?.createNotificationChannel(
      AndroidNotificationChannel(
        _channelId,
        name,
        description: description,
        importance: Importance.high,
      ),
    );
  }

  @override
  Future<void> cancelScheduled() => _plugin.cancelAllPendingNotifications();

  @override
  Future<void> cancelAll() => _plugin.cancelAll();

  @override
  Future<void> schedule(AlertMessage message) => _plugin.zonedSchedule(
    id: message.id,
    title: message.title,
    body: message.body,
    payload: message.reminderId,
    scheduledDate: tz.TZDateTime.from(message.atUtc!, tz.UTC),
    notificationDetails: _details,
    androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
  );

  @override
  Future<void> show(AlertMessage message) => _plugin.show(
    id: message.id,
    title: message.title,
    body: message.body,
    payload: message.reminderId,
    notificationDetails: _details,
  );
}

/// Keeps alerts in memory: for tests, and where there are no notifications.
class FakeAlerts implements AlertsPlatform {
  FakeAlerts({this.enabled = true, this.grantOnRequest = false});

  bool enabled;

  /// What the system prompt answers.
  bool grantOnRequest;

  final scheduled = <int, AlertMessage>{};
  final shown = <AlertMessage>[];
  int permissionRequests = 0;
  int settingsOpened = 0;
  String? channelName;
  String? launchId;
  ValueChanged<String>? _onTap;

  /// Taps an alert as the user would.
  void tap(String reminderId) => _onTap?.call(reminderId);

  @override
  Future<void> init({ValueChanged<String>? onTap}) async => _onTap = onTap;

  @override
  Future<String?> launchReminderId() async => launchId;

  @override
  Future<bool> areEnabled() async => enabled;

  @override
  Future<bool> requestPermission() async {
    permissionRequests++;
    enabled = enabled || grantOnRequest;
    return enabled;
  }

  @override
  Future<void> openSettings() async => settingsOpened++;

  @override
  Future<void> ensureChannel({
    required String name,
    required String description,
  }) async => channelName = name;

  @override
  Future<void> cancelScheduled() async => scheduled.clear();

  @override
  Future<void> cancelAll() async {
    scheduled.clear();
    shown.clear();
  }

  @override
  Future<void> schedule(AlertMessage message) async =>
      scheduled[message.id] = message;

  @override
  Future<void> show(AlertMessage message) async => shown.add(message);
}
