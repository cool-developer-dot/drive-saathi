import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  final manifest = File('android/app/src/main/AndroidManifest.xml')
      .readAsStringSync();

  test('alerts use inexact timing: no exact-alarm permission', () {
    expect(manifest, isNot(contains('SCHEDULE_EXACT_ALARM')));
    expect(manifest, isNot(contains('USE_EXACT_ALARM')));
  });

  test('alerts can be shown and planned again after a restart', () {
    expect(manifest, contains('android.permission.POST_NOTIFICATIONS'));
    expect(manifest, contains('android.permission.RECEIVE_BOOT_COMPLETED'));
    expect(manifest, contains('ScheduledNotificationBootReceiver'));
    expect(manifest, contains('android.intent.action.MY_PACKAGE_REPLACED'));
  });

  test('backups need no storage or network permission', () {
    for (final permission in [
      'READ_EXTERNAL_STORAGE',
      'WRITE_EXTERNAL_STORAGE',
      'MANAGE_EXTERNAL_STORAGE',
      'READ_MEDIA',
      'android.permission.INTERNET',
    ]) {
      expect(manifest, isNot(contains(permission)));
    }
  });

  test('a zip from another app opens in the one running copy of this app', () {
    final activity = manifest.substring(
      manifest.indexOf('android:name=".MainActivity"'),
      manifest.indexOf('</activity>'),
    );
    expect(activity, contains('android:launchMode="singleTask"'));
    expect(activity, contains('android.intent.action.VIEW'));
    expect(activity, contains('android:mimeType="application/zip"'));
    // Only files another app hands over, never a path on the phone.
    expect(activity, contains('android:scheme="content"'));
    expect(activity, isNot(contains('android:scheme="file"')));
  });

  test('what the daily check does not need stays out of the app', () {
    for (final name in [
      'android.permission.FOREGROUND_SERVICE',
      'android.permission.FOREGROUND_SERVICE_SHORT_SERVICE',
      'android.permission.ACCESS_NETWORK_STATE',
      'androidx.work.impl.foreground.SystemForegroundService',
    ]) {
      expect(
        manifest,
        matches(RegExp('android:name="$name"\\s+tools:node="remove"')),
        reason: name,
      );
    }
  });
}
