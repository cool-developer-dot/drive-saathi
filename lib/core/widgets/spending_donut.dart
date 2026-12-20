import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/ds_colors.dart';
import '../theme/tokens.dart';
import '../theme/typography.dart';

class DonutSlice {
  const DonutSlice({
    required this.label,
    required this.amountMinor,
    required this.color,
  });

  final String label;
  final int amountMinor;
  final Color color;
}

/// Where the money went: a ring of slices with the total in the middle and
/// a legend that names every slice with its amount and share, so colour is
/// never the only way to tell them apart. Starts at the top and runs
/// clockwise, or anticlockwise in right-to-left languages.
class SpendingDonut extends StatelessWidget {
  const SpendingDonut({
    super.key,
    required this.slices,
    required this.total,
    required this.money,
    required this.percent,
    required this.underOnePercent,
    this.size = 168,
  });

  final List<DonutSlice> slices;

  /// The total, shown in the middle.
  final String total;
  final String Function(int minor) money;
  final String Function(int percent) percent;

  /// Shown for a slice that is more than nothing but rounds to 0%.
  final String underOnePercent;
  final double size;

  String _share(int amountMinor, int sum) {
    final share = amountMinor * 100 / sum;
    return amountMinor > 0 && share < 0.5
        ? underOnePercent
        : percent(share.round());
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.ds;
    final text = Theme.of(context).textTheme;
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final shown = [
      for (final s in slices)
        if (s.amountMinor > 0) s,
    ];
    final sum = shown.fold<int>(0, (a, s) => a + s.amountMinor);
    final ring = isRtl ? shown.reversed.toList() : shown;

    return Column(
      children: [
        SizedBox.square(
          dimension: size,
          child: Stack(
            alignment: Alignment.center,
            children: [
              PieChart(
                PieChartData(
                  startDegreeOffset: -90,
                  sectionsSpace: shown.length > 1 ? 2 : 0,
                  centerSpaceRadius: size / 2 - 24,
                  pieTouchData: PieTouchData(enabled: false),
                  borderData: FlBorderData(show: false),
                  sections: [
                    for (final s in ring)
                      PieChartSectionData(
                        value: s.amountMinor.toDouble(),
                        color: s.color,
                        radius: 22,
                        showTitle: false,
                      ),
                  ],
                ),
                duration: DsMotion.of(context, DsMotion.slow),
              ),
              Padding(
                padding: const EdgeInsets.all(DsSpacing.xl),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    total,
                    style: figureStyle(text.titleLarge!)
                        .copyWith(color: colors.textPrimary),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: DsSpacing.md),
        for (final s in shown)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: DsSpacing.xxs + 1),
            child: Row(
              children: [
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: s.color,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: DsSpacing.xs),
                Expanded(child: Text(s.label, style: text.bodyMedium)),
                const SizedBox(width: DsSpacing.xs),
                Text(
                  money(s.amountMinor),
                  style: figureStyle(
                    text.bodyMedium!,
                    weight: FontWeight.w600,
                  ).copyWith(color: colors.textPrimary),
                ),
                SizedBox(
                  width: 44,
                  child: Text(
                    _share(s.amountMinor, sum),
                    textAlign: TextAlign.end,
                    style: text.bodySmall?.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
