import 'package:drive_saathi/app/app_links.dart';
import 'package:drive_saathi/app/app_version.dart';
import 'package:drive_saathi/app/flavor.dart';
import 'package:drive_saathi/app/providers.dart';
import 'package:drive_saathi/app/routes.dart';
import 'package:drive_saathi/features/about/about_screen.dart';
import 'package:drive_saathi/features/about/licences.dart';
import 'package:drive_saathi/l10n/gen/app_localizations.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/app_pump.dart';
import '../helpers/fake_device.dart';
import '../helpers/test_harness.dart';

void main() {
  setUpAll(loadAppFonts);

  Future<void> pump(
    WidgetTester tester,
    Variant v,
    FakeDevice device, {
    Size size = const Size(360, 800),
    double textScale = 1,
  }) => pumpAppWithData(
    tester,
    v.preferences,
    size: size,
    textScale: textScale,
    extra: [
      appFlavorProvider.overrideWithValue(AppFlavor.prod),
      deviceChannelProvider.overrideWithValue(device),
    ],
  );

  for (final v in [goldenVariants[0], goldenVariants[2], goldenVariants[3]]) {
    final l = lookupAppLocalizations(Locale(v.language));

    group(v.language, () {
      testWidgets('opens from Settings in the store app, with every part', (
        tester,
      ) async {
        final device = FakeDevice();
        await pump(tester, v, device);
        await pushRoute(tester, AppRoutes.settings);
        await tester.scrollUntilVisible(find.text(l.aboutTitle), 200);
        await tester.tap(find.text(l.aboutTitle));
        await tester.pumpAndSettle();
        expect(find.byType(AboutScreen), findsOneWidget);
        expect(find.textContaining(shownVersion), findsOneWidget);
        expect(find.text(l.aboutPrivacy), findsOneWidget);

        await tester.tap(find.text(l.aboutPolicy));
        await tester.tap(find.text(l.aboutSupport));
        await tester.pumpAndSettle();
        expect(device.opened.map((u) => '$u'), [
          '${AppLinks.privacyPolicy}#${v.language}',
          'mailto:${AppLinks.supportEmail}',
        ]);
        expect(find.text(l.aboutLinkCopied), findsNothing);
      });

      testWidgets('without a browser or email app the address is copied', (
        tester,
      ) async {
        final copied = <String>[];
        tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          (call) async {
            if (call.method == 'Clipboard.setData') {
              copied.add((call.arguments as Map)['text'] as String);
            }
            return null;
          },
        );
        addTearDown(
          () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
            SystemChannels.platform,
            null,
          ),
        );
        await pump(tester, v, FakeDevice(canOpen: false));
        await pushRoute(tester, AppRoutes.about);
        await tester.tap(find.text(l.aboutPolicy));
        await tester.pumpAndSettle();
        expect(find.text(l.aboutLinkCopied), findsOneWidget);
        await tester.tap(find.text(l.aboutSupport));
        await tester.pumpAndSettle();
        expect(copied, [
          '${AppLinks.privacyPolicy}#${v.language}',
          AppLinks.supportEmail,
        ]);
      });

      for (final scale in [1.0, 1.3]) {
        testWidgets('fits a small phone, text x$scale', (tester) async {
          final device = FakeDevice();
          await pump(
            tester,
            v,
            device,
            size: const Size(360, 640),
            textScale: scale,
          );
          await pushRoute(tester, AppRoutes.about);
          await tester.scrollUntilVisible(find.text(l.aboutLicences), 100);
          await tester.ensureVisible(find.text(l.aboutLicences));
          await tester.pumpAndSettle();
          await tester.tap(find.text(l.aboutLicences));
          await tester.pumpAndSettle();
          expect(find.byType(LicensePage), findsOneWidget);
        });
      }
    });
  }

  test('the licence page has every font in the app', () async {
    registerFontLicences();
    final names = <String>{};
    await for (final entry in LicenseRegistry.licenses) {
      if (entry.paragraphs.any((p) => p.text.contains('SIL OPEN FONT'))) {
        names.addAll(entry.packages);
      }
    }
    expect(
      names,
      containsAll(['Inter', 'Noto Naskh Arabic', 'Noto Nastaliq Urdu']),
    );
  });

  test('the version is shown with its build number', () {
    expect(shownVersion, matches(RegExp(r'^\d+\.\d+\.\d+ \(\d+\)$')));
    expect(
      shownVersion.replaceFirst(' (', '+').replaceFirst(')', ''),
      appVersion,
    );
  });
}
