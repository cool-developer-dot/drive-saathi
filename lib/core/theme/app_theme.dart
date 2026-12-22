import 'package:material_ui/material_ui.dart';

import 'ds_colors.dart';
import 'tokens.dart';
import 'typography.dart';

/// Builds the "calm premium" Material 3 theme for one brightness and language.
ThemeData buildAppTheme({
  required Brightness brightness,
  required String languageCode,
}) {
  final colors = brightness == Brightness.light
      ? DsColors.light
      : DsColors.dark;
  final scheme =
      ColorScheme.fromSeed(
        seedColor: DsPalette.teal700,
        brightness: brightness,
      ).copyWith(
        primary: colors.brand,
        onPrimary: colors.onBrand,
        surface: colors.background,
        onSurface: colors.textPrimary,
        onSurfaceVariant: colors.textSecondary,
        surfaceContainerLowest: colors.surfaceSolid,
        surfaceContainerLow: colors.surfaceSolid,
        surfaceContainer: colors.surfaceMuted,
        surfaceContainerHigh: colors.surfaceMuted,
        outline: colors.outline,
        outlineVariant: colors.outline,
        error: colors.overdue,
      );

  final textTheme = buildTextTheme(languageCode)
      .apply(bodyColor: colors.textPrimary, displayColor: colors.textPrimary);

  final fieldBorder = OutlineInputBorder(
    borderRadius: BorderRadius.circular(DsRadii.field),
    borderSide: BorderSide.none,
  );

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
    scaffoldBackgroundColor: colors.background,
    textTheme: textTheme,
    extensions: [colors],
    datePickerTheme: DatePickerThemeData(
      // The picker's header has a fixed height, too low for Nastaliq.
      headerHeadlineStyle: textTheme.headlineSmall?.copyWith(
        fontFamilyFallback: textTheme.bodyLarge?.fontFamilyFallback,
        height: 1.3,
      ),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: colors.background,
      foregroundColor: colors.textPrimary,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: textTheme.titleLarge,
    ),
    cardTheme: CardThemeData(
      color: colors.surfaceSolid,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(DsRadii.card),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        shape: const StadiumBorder(),
        minimumSize: const Size(64, 52),
        padding: const EdgeInsets.symmetric(horizontal: DsSpacing.lg),
        textStyle: textTheme.labelLarge,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        shape: const StadiumBorder(),
        minimumSize: const Size(64, 52),
        padding: const EdgeInsets.symmetric(horizontal: DsSpacing.lg),
        side: BorderSide(color: colors.outline),
        foregroundColor: colors.textPrimary,
        textStyle: textTheme.labelLarge,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        shape: const StadiumBorder(),
        textStyle: textTheme.labelLarge,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: colors.surfaceMuted,
      border: fieldBorder,
      enabledBorder: fieldBorder,
      focusedBorder: fieldBorder.copyWith(
        borderSide: BorderSide(color: colors.brand, width: 1.5),
      ),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: DsSpacing.md,
        vertical: DsSpacing.md,
      ),
      labelStyle: textTheme.bodyMedium?.copyWith(color: colors.textSecondary),
      hintStyle: textTheme.bodyMedium?.copyWith(color: colors.textSecondary),
    ),
    chipTheme: ChipThemeData(
      shape: const StadiumBorder(),
      side: BorderSide(color: colors.outline),
      backgroundColor: colors.surfaceSolid,
      selectedColor: colors.brand.withValues(alpha: 0.16),
      labelStyle: textTheme.labelLarge,
      padding: const EdgeInsets.symmetric(
        horizontal: DsSpacing.xs,
        vertical: 6,
      ),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: SegmentedButton.styleFrom(
        textStyle: textTheme.labelLarge,
        selectedBackgroundColor: colors.brand.withValues(alpha: 0.16),
        selectedForegroundColor: colors.textPrimary,
        side: BorderSide(color: colors.outline),
      ),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(DsRadii.field),
      ),
    ),
    dividerTheme: DividerThemeData(color: colors.outline, space: 1),
    // The scheme's outline is our faint divider colour, which Material uses
    // for an "off" switch: on a dark card it read as disabled. Off switches
    // use the secondary text colour instead; on and disabled keep defaults.
    switchTheme: SwitchThemeData(
      thumbColor: _offOnly(colors.textSecondary),
      trackOutlineColor: _offOnly(colors.textSecondary),
    ),
    listTileTheme: ListTileThemeData(
      iconColor: colors.textSecondary,
      titleTextStyle: textTheme.bodyLarge,
      subtitleTextStyle: textTheme.bodySmall?.copyWith(
        color: colors.textSecondary,
      ),
    ),
  );
}

/// [color] for an enabled, unselected control; Material's default otherwise.
WidgetStateProperty<Color?> _offOnly(Color color) =>
    WidgetStateProperty.resolveWith(
      (states) =>
          states.contains(WidgetState.selected) ||
              states.contains(WidgetState.disabled)
          ? null
          : color,
    );
