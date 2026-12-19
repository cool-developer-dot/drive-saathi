import 'package:material_ui/material_ui.dart';

abstract final class DsFonts {
  static const inter = 'Inter';
  static const nastaliq = 'NotoNastaliqUrdu';
  static const naskh = 'NotoNaskhArabic';
  static const plexArabic = 'IBMPlexSansArabic';

  /// Arabic body font. Week 1 decision: compare Naskh and Plex on the 3 GB
  /// phone, then set the winner here.
  static const arabic = naskh;
}

/// Sets weight on both the static and the variable-font axis, because Flutter
/// does not map [FontWeight] onto a variable font's `wght` axis by itself.
TextStyle _weighted(TextStyle style, FontWeight weight) => style.copyWith(
  fontWeight: weight,
  fontVariations: [FontVariation('wght', weight.value.toDouble())],
);

TextStyle _style(
  double size,
  FontWeight weight, {
  required String family,
  List<String> fallback = const [],
  double height = 1.35,
  double letterSpacing = 0,
}) {
  return _weighted(
    TextStyle(
      fontFamily: family,
      fontFamilyFallback: fallback,
      fontSize: size,
      height: height,
      letterSpacing: letterSpacing,
    ),
    weight,
  );
}

/// Builds the type scale for a language.
///
/// Urdu uses Nastaliq for titles (with the extra line height it needs) and
/// Naskh for dense text and numbers; Arabic uses one Arabic face; Latin text
/// always falls back to Inter so mixed text and digits stay crisp.
TextTheme buildTextTheme(String languageCode) {
  final String titleFamily;
  final String bodyFamily;
  final double titleHeight;
  final double bodyHeight;
  final List<String> fallback;

  switch (languageCode) {
    // Body text lists Inter first so Latin words (names, plates, units) stay
    // sans-serif; Arabic-script characters fall through to the Arabic face.
    case 'ur':
      titleFamily = DsFonts.nastaliq;
      bodyFamily = DsFonts.inter;
      titleHeight = 2.0;
      bodyHeight = 1.6;
      // Inter before Naskh: Nastaliq has no Latin letters, and Naskh's are
      // serif, so "English" or a car name in a title would look out of place.
      fallback = const [DsFonts.inter, DsFonts.naskh];
    case 'ar':
      titleFamily = DsFonts.inter;
      bodyFamily = DsFonts.inter;
      titleHeight = 1.5;
      bodyHeight = 1.55;
      fallback = const [DsFonts.arabic];
    default:
      titleFamily = DsFonts.inter;
      bodyFamily = DsFonts.inter;
      titleHeight = 1.25;
      bodyHeight = 1.45;
      fallback = const [DsFonts.naskh];
  }

  TextStyle title(double size, FontWeight weight) => _style(
    size,
    weight,
    family: titleFamily,
    fallback: fallback,
    height: titleHeight,
    letterSpacing: languageCode == 'en' ? -0.2 : 0,
  );

  TextStyle body(double size, FontWeight weight) => _style(
    size,
    weight,
    family: bodyFamily,
    fallback: fallback,
    height: bodyHeight,
  );

  return TextTheme(
    displayLarge: title(48, FontWeight.w700),
    displayMedium: title(40, FontWeight.w700),
    displaySmall: title(34, FontWeight.w700),
    headlineLarge: title(30, FontWeight.w700),
    headlineMedium: title(26, FontWeight.w700),
    headlineSmall: title(22, FontWeight.w700),
    titleLarge: title(20, FontWeight.w600),
    titleMedium: body(16, FontWeight.w600),
    titleSmall: body(14, FontWeight.w600),
    bodyLarge: body(16, FontWeight.w400),
    bodyMedium: body(14, FontWeight.w400),
    bodySmall: body(12, FontWeight.w400),
    labelLarge: body(14, FontWeight.w600),
    labelMedium: body(12, FontWeight.w600),
    labelSmall: body(11, FontWeight.w600),
  );
}

/// Numbers: Inter with tabular figures so columns of amounts line up.
/// Arabic-Indic digits fall back to Naskh.
TextStyle figureStyle(TextStyle base, {FontWeight weight = FontWeight.w700}) {
  return _weighted(
    base.copyWith(
      fontFamily: DsFonts.inter,
      fontFamilyFallback: const [DsFonts.naskh],
      fontFeatures: const [FontFeature.tabularFigures()],
      height: 1.15,
      // No negative tracking: with the bidi isolates used in Urdu and Arabic
      // it makes Flutter under-measure the line and drop the last glyph.
      letterSpacing: 0,
    ),
    weight,
  );
}
