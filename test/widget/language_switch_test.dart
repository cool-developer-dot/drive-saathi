import 'package:drive_saathi/app/app.dart';
import 'package:drive_saathi/data/repositories/settings_store.dart';
import 'package:drive_saathi/domain/preferences.dart';
import 'package:drive_saathi/features/onboarding/onboarding_screen.dart';
import 'package:drive_saathi/l10n/gen/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/test_harness.dart';

void main() {
  testWidgets('switching language re-renders the app at once, with RTL', (
    tester,
  ) async {
    final store = MemorySettingsStore();
    await tester.pumpWidget(
      ProviderScope(
        overrides: testOverrides(
          preferences: const AppPreferences(),
          store: store,
        ),
        child: const DriveSaathiApp(),
      ),
    );
    await tester.pumpAndSettle();

    final en = lookupAppLocalizations(const Locale('en'));
    final ur = lookupAppLocalizations(const Locale('ur'));
    final ar = lookupAppLocalizations(const Locale('ar'));

    TextDirection direction() =>
        Directionality.of(tester.element(find.byType(OnboardingScreen)));

    expect(find.text(en.onboardingLanguageTitle), findsOneWidget);
    expect(direction(), TextDirection.ltr);

    await tester.tap(find.text('اردو'));
    await tester.pumpAndSettle();
    expect(find.text(ur.onboardingLanguageTitle), findsOneWidget);
    expect(direction(), TextDirection.rtl);
    expect((await store.readAll())['language'], 'ur');

    await tester.tap(find.text('العربية'));
    await tester.pumpAndSettle();
    expect(find.text(ar.onboardingLanguageTitle), findsOneWidget);
    expect(direction(), TextDirection.rtl);

    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();
    expect(find.text(en.onboardingLanguageTitle), findsOneWidget);
    expect(direction(), TextDirection.ltr);
  });

  testWidgets('onboarding pre-selects the region from the SIM', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: testOverrides(
          preferences: const AppPreferences(languageCode: 'en'),
          simCountry: 'GB',
        ),
        child: const DriveSaathiApp(),
      ),
    );
    await tester.pumpAndSettle();

    final en = lookupAppLocalizations(const Locale('en'));
    await tester.tap(find.text(en.actionContinue));
    await tester.pumpAndSettle();

    expect(find.text(en.regionSourceSim), findsOneWidget);
    expect(find.text('United Kingdom'), findsOneWidget);
    expect(find.text('GBP · £ · mi · MPG (UK)'), findsOneWidget);
  });
}
