import 'dart:io';

import 'package:drive_saathi/app/ad_ids.dart';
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

  test('only these files can go online', () {
    // Anything new here also changes store/permissions.txt, the privacy
    // policy and Data safety.
    expect(manifest, contains('android.permission.INTERNET'));
    expect(manifest, contains('android.permission.ACCESS_NETWORK_STATE'));
    final online = <String>{};
    for (final file in Directory('lib').listSync(recursive: true)) {
      if (file is! File || !file.path.endsWith('.dart')) continue;
      final source = file.readAsStringSync();
      if ([
        'HttpClient',
        'package:http',
        'Socket',
        'package:firebase',
        'package:cloud_firestore',
        'package:google_mobile_ads',
        'package:google_sign_in',
        'package:in_app_purchase',
        'Image.network',
        'NetworkImage',
      ].any(source.contains)) {
        online.add(file.path);
      }
    }
    expect(online, {
      'lib/platform/firebase_platform.dart',
      'lib/platform/ads_platform.dart',
      'lib/platform/drive_platform.dart',
      'lib/platform/pro_platform.dart',
    });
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

  test('usage counts are off by default and never used for ads', () {
    for (final setting in [
      'firebase_analytics_collection_enabled',
      'google_analytics_adid_collection_enabled',
      'google_analytics_ssaid_collection_enabled',
      'google_analytics_default_allow_ad_personalization_signals',
      'google_analytics_automatic_screen_reporting_enabled',
    ]) {
      expect(
        manifest,
        matches(RegExp('"$setting"\\s+android:value="false"')),
        reason: setting,
      );
    }
  });

  group('ads', () {
    final gradle = File('android/app/build.gradle.kts').readAsStringSync();

    test('the ads library may measure nothing before consent', () {
      expect(
        manifest,
        matches(
          RegExp(
            r'com\.google\.android\.gms\.ads\.DELAY_APP_MEASUREMENT_INIT"\s+'
            'android:value="true"',
          ),
        ),
      );
    });

    test('the AdMob app id comes from ad_ids.dart; dev has the test one', () {
      expect(manifest, contains(r'android:value="${adMobApp}"'));
      final pattern = RegExp(r"storeApp = '(ca-app-pub-[0-9]+~[0-9]+)'");
      expect(
        pattern.firstMatch(File('lib/app/ad_ids.dart').readAsStringSync())![1],
        AdIds.storeApp,
      );
      expect(
        gradle,
        matches(
          RegExp(r'create\("dev"\) \{[^}]*\["adMobApp"\] = testAdMobApp'),
        ),
      );
      expect(
        gradle,
        contains('testAdMobApp = "ca-app-pub-3940256099942544~3347511713"'),
      );
    });

    test('tests and the dev app only ever load test ads', () {
      expect(AdIds.banner, startsWith('ca-app-pub-3940256099942544/'));
      expect(AdIds.rewarded, startsWith('ca-app-pub-3940256099942544/'));
    });

    test('Android’s trackers that come with the library stay out', () {
      for (final name in [
        'android.permission.ACCESS_ADSERVICES_TOPICS',
        'android.permission.ACCESS_ADSERVICES_ATTRIBUTION',
        'android.permission.ACCESS_ADSERVICES_CUSTOM_AUDIENCE',
        'com.google.android.finsky.permission'
            '.BIND_GET_INSTALL_REFERRER_SERVICE',
      ]) {
        expect(
          manifest,
          matches(RegExp('android:name="$name"\\s+tools:node="remove"')),
          reason: name,
        );
      }
    });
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
