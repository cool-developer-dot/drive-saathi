import 'package:material_ui/material_ui.dart';

/// Raw palette. Screens use [DsColors] roles, never these directly.
abstract final class DsPalette {
  static const teal900 = Color(0xFF134E4A);
  static const teal700 = Color(0xFF0F766E);
  static const teal400 = Color(0xFF2DD4BF);
  static const teal100 = Color(0xFFCCFBF1);
}

/// Colour roles for DriveSaathi, light and dark.
///
/// Text roles meet 4.5:1 contrast on [surfaceSolid] and [background].
@immutable
class DsColors extends ThemeExtension<DsColors> {
  const DsColors({
    required this.brand,
    required this.onBrand,
    required this.background,
    required this.surfaceSolid,
    required this.surfaceMuted,
    required this.outline,
    required this.textPrimary,
    required this.textSecondary,
    required this.glassTint,
    required this.glassBorder,
    required this.glassFallback,
    required this.heroGlowStart,
    required this.heroGlowEnd,
    required this.dueSoon,
    required this.overdue,
    required this.done,
    required this.chartFuel,
    required this.chartOther,
    required this.chartMaintenance,
    required this.chartInsuranceTax,
    required this.chartRest,
  });

  final Color brand;
  final Color onBrand;
  final Color background;

  /// Surface for every number and paragraph of text.
  final Color surfaceSolid;
  final Color surfaceMuted;
  final Color outline;
  final Color textPrimary;
  final Color textSecondary;

  /// Frosted glass fill; only icons, labels and short titles sit on it.
  final Color glassTint;
  final Color glassBorder;

  /// Solid stand-in for glass on low-end phones or with reduce transparency.
  final Color glassFallback;
  final Color heroGlowStart;
  final Color heroGlowEnd;
  final Color dueSoon;
  final Color overdue;
  final Color done;
  final Color chartFuel;
  final Color chartOther;

  /// Spending donut slices. With [chartFuel] they pass the colour-blind
  /// checks for every pair in both themes; the rest is a neutral grey.
  final Color chartMaintenance;
  final Color chartInsuranceTax;
  final Color chartRest;

  static const light = DsColors(
    brand: DsPalette.teal700,
    onBrand: Colors.white,
    background: Color(0xFFF3F7F6),
    surfaceSolid: Colors.white,
    surfaceMuted: Color(0xFFE8F1EF),
    outline: Color(0xFFD5E2DF),
    textPrimary: Color(0xFF0B1F1E),
    textSecondary: Color(0xFF4A5E5B),
    glassTint: Color(0x99FFFFFF),
    glassBorder: Color(0xB3FFFFFF),
    glassFallback: Color(0xFFF7FBFA),
    heroGlowStart: DsPalette.teal100,
    heroGlowEnd: Color(0x00F3F7F6),
    dueSoon: Color(0xFFB45309),
    overdue: Color(0xFFB91C1C),
    done: Color(0xFF15803D),
    chartFuel: Color(0xFF0D9488),
    chartOther: Color(0xFF8FCFC5),
    chartMaintenance: Color(0xFF257DE0),
    chartInsuranceTax: Color(0xFFF47230),
    chartRest: Color(0xFFA3ADAB),
  );

  static const dark = DsColors(
    brand: DsPalette.teal400,
    onBrand: Color(0xFF032623),
    background: Color(0xFF0A1113),
    surfaceSolid: Color(0xFF121C1F),
    surfaceMuted: Color(0xFF1B282B),
    outline: Color(0xFF26363A),
    textPrimary: Color(0xFFE7F0EF),
    textSecondary: Color(0xFF9DB2AF),
    glassTint: Color(0x8C1A2629),
    glassBorder: Color(0x1FFFFFFF),
    glassFallback: Color(0xFF172326),
    heroGlowStart: DsPalette.teal900,
    heroGlowEnd: Color(0x000A1113),
    dueSoon: Color(0xFFFBBF24),
    overdue: Color(0xFFF87171),
    done: Color(0xFF4ADE80),
    chartFuel: Color(0xFF14A394),
    chartOther: Color(0xFF3B6762),
    chartMaintenance: Color(0xFF338CED),
    chartInsuranceTax: Color(0xFFE76624),
    chartRest: Color(0xFF5E6A68),
  );

  @override
  DsColors copyWith({
    Color? brand,
    Color? onBrand,
    Color? background,
    Color? surfaceSolid,
    Color? surfaceMuted,
    Color? outline,
    Color? textPrimary,
    Color? textSecondary,
    Color? glassTint,
    Color? glassBorder,
    Color? glassFallback,
    Color? heroGlowStart,
    Color? heroGlowEnd,
    Color? dueSoon,
    Color? overdue,
    Color? done,
    Color? chartFuel,
    Color? chartOther,
    Color? chartMaintenance,
    Color? chartInsuranceTax,
    Color? chartRest,
  }) {
    return DsColors(
      brand: brand ?? this.brand,
      onBrand: onBrand ?? this.onBrand,
      background: background ?? this.background,
      surfaceSolid: surfaceSolid ?? this.surfaceSolid,
      surfaceMuted: surfaceMuted ?? this.surfaceMuted,
      outline: outline ?? this.outline,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      glassTint: glassTint ?? this.glassTint,
      glassBorder: glassBorder ?? this.glassBorder,
      glassFallback: glassFallback ?? this.glassFallback,
      heroGlowStart: heroGlowStart ?? this.heroGlowStart,
      heroGlowEnd: heroGlowEnd ?? this.heroGlowEnd,
      dueSoon: dueSoon ?? this.dueSoon,
      overdue: overdue ?? this.overdue,
      done: done ?? this.done,
      chartFuel: chartFuel ?? this.chartFuel,
      chartOther: chartOther ?? this.chartOther,
      chartMaintenance: chartMaintenance ?? this.chartMaintenance,
      chartInsuranceTax: chartInsuranceTax ?? this.chartInsuranceTax,
      chartRest: chartRest ?? this.chartRest,
    );
  }

  @override
  DsColors lerp(DsColors? other, double t) {
    if (other == null) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    return DsColors(
      brand: l(brand, other.brand),
      onBrand: l(onBrand, other.onBrand),
      background: l(background, other.background),
      surfaceSolid: l(surfaceSolid, other.surfaceSolid),
      surfaceMuted: l(surfaceMuted, other.surfaceMuted),
      outline: l(outline, other.outline),
      textPrimary: l(textPrimary, other.textPrimary),
      textSecondary: l(textSecondary, other.textSecondary),
      glassTint: l(glassTint, other.glassTint),
      glassBorder: l(glassBorder, other.glassBorder),
      glassFallback: l(glassFallback, other.glassFallback),
      heroGlowStart: l(heroGlowStart, other.heroGlowStart),
      heroGlowEnd: l(heroGlowEnd, other.heroGlowEnd),
      dueSoon: l(dueSoon, other.dueSoon),
      overdue: l(overdue, other.overdue),
      done: l(done, other.done),
      chartFuel: l(chartFuel, other.chartFuel),
      chartOther: l(chartOther, other.chartOther),
      chartMaintenance: l(chartMaintenance, other.chartMaintenance),
      chartInsuranceTax: l(chartInsuranceTax, other.chartInsuranceTax),
      chartRest: l(chartRest, other.chartRest),
    );
  }
}

extension DsColorsContext on BuildContext {
  DsColors get ds => Theme.of(this).extension<DsColors>()!;
}
