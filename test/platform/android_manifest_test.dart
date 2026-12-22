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

  test('the app goes online, and only Firebase does', () {
    // Since build 2, for feedback and crash reports. Anything new here also
    // changes store/permissions.txt, the privacy policy and Data safety.
    expect(manifest, contains('android.permission.INTERNET'));
    expect(manifest, contains('android.permission.ACCESS_NETWORK_STATE'));
    final online = <String>[];
    for (final file in Directory('lib').listSync(recursive: true)) {
      if (file is! File || !file.path.endsWith('.dart')) continue;
      final source = file.readAsStringSync();
      if ([
        'HttpClient',
        'package:http',
        'Socket',
        'package:firebase',
        'package:cloud_firestore',
        'Image.network',
        'NetworkImage',
      ].any(source.contains)) {
        online.add(file.path);
      }
    }
    expect(online, ['lib/platform/firebase_platform.dart']);
  });

  test('Firebase never starts by itself and collects nothing by itself', () {
    expect(
      manifest,
      matches(
        RegExp(
          r'com\.google\.firebase\.provider\.FirebaseInitProvider"\s+'
          r'android:authorities="[^"]+"\s+tools:node="remove"',
        ),
      ),
    );
    for (final setting in [
      'firebase_crashlytics_collection_enabled',
      'firebase_sessions_enabled',
    ]) {
      expect(
        manifest,
        matches(RegExp('"$setting"\\s+android:value="false"')),
        reason: setting,
      );
    }
  });

  test('no Analytics and no ads', () {
    final packages = File('pubspec.lock').readAsStringSync();
    expect(packages, isNot(contains('firebase_analytics')));
    expect(packages, isNot(contains('google_mobile_ads')));
    expect(manifest, isNot(contains('AD_ID')));
  });

  test('backups need no storage permission', () {
    for (final permission in [
      'READ_EXTERNAL_STORAGE',
      'WRITE_EXTERNAL_STORAGE',
      'MANAGE_EXTERNAL_STORAGE',
      'READ_MEDIA',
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
      'com.google.android.providers.gsf.permission.READ_GSERVICES',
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
