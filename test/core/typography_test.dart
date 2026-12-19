import 'package:drive_saathi/core/theme/typography.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // Nastaliq and Naskh ship their own serif Latin letters, so Inter must be
  // tried first or English names inside Urdu and Arabic text turn serif.
  for (final language in ['en', 'ur', 'ar']) {
    test('$language: every text style tries Inter first', () {
      final theme = buildTextTheme(language);
      final styles = {
        'displayLarge': theme.displayLarge,
        'headlineSmall': theme.headlineSmall,
        'titleLarge': theme.titleLarge,
        'titleMedium': theme.titleMedium,
        'bodyMedium': theme.bodyMedium,
        'labelSmall': theme.labelSmall,
      };
      for (final MapEntry(key: name, value: style) in styles.entries) {
        expect(style!.fontFamily, DsFonts.inter, reason: name);
        expect(
          style.fontFamilyFallback,
          isNot(contains(DsFonts.inter)),
          reason: name,
        );
      }
    });
  }

  test('Urdu titles use Nastaliq for Urdu letters, body text Naskh', () {
    final theme = buildTextTheme('ur');
    expect(theme.headlineSmall!.fontFamilyFallback!.first, DsFonts.nastaliq);
    expect(theme.headlineSmall!.height, 2.0);
    expect(theme.bodyMedium!.fontFamilyFallback!.first, DsFonts.naskh);
  });
}
