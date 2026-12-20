import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/ds_colors.dart';
import '../theme/tokens.dart';

class TrendPoint {
  const TrendPoint(this.month, this.value);

  final DateTime month;

  /// Null for a month with nothing to show; the line has a gap there.
  final double? value;
}

/// One value per month as a line with dots. In right-to-left languages the
/// time axis runs right to left and the value axis sits on the right.
/// Tap a dot to read its month and value.
class TrendLineChart extends StatelessWidget {
  const TrendLineChart({
    super.key,
    required this.points,
    required this.color,
    required this.monthLabel,
    required this.axisLabel,
    required this.valueLabel,
    this.height = 160,
  });

  final List<TrendPoint> points;
  final Color color;
  final String Function(DateTime month) monthLabel;

  /// Short labels for the value axis, with as many [decimals] as the
  /// grid step needs: none for 20, 40, 60; one for 2.5, 5.0, 7.5.
  final String Function(double value, int decimals) axisLabel;

  /// The full value, for the tooltip.
  final String Function(double value) valueLabel;
  final double height;

  @override
  Widget build(BuildContext context) {
    final colors = context.ds;
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final data = isRtl ? points.reversed.toList() : points;
    final values = [
      for (final p in data)
        if (p.value != null) p.value!,
    ];
    final labelStyle = Theme.of(context).textTheme.labelSmall
        ?.copyWith(color: colors.textSecondary);

    final (minY, maxY, step) = niceScale(
      values.reduce(math.min),
      values.reduce(math.max),
    );
    final decimals = stepDecimals(step);

    // Every month labelled up to 6; beyond that every other one, always
    // including the latest.
    final latest = isRtl ? 0 : data.length - 1;
    bool labelled(int i) => data.length <= 6 || (latest - i).isEven;

    final valueTitles = AxisTitles(
      sideTitles: SideTitles(
        showTitles: true,
        reservedSize: 44,
        interval: step,
        getTitlesWidget: (value, meta) => SideTitleWidget(
          meta: meta,
          child: Text(axisLabel(value, decimals), style: labelStyle),
        ),
      ),
    );

    return Container(
      height: height,
      // Room for the top value label, centred on the top line.
      padding: const EdgeInsets.only(top: DsSpacing.xs),
      child: LineChart(
        LineChartData(
          minX: data.length == 1 ? -0.5 : 0,
          maxX: data.length == 1 ? 0.5 : data.length - 1.0,
          minY: minY,
          maxY: maxY,
          gridData: FlGridData(
            drawVerticalLine: false,
            horizontalInterval: step,
            getDrawingHorizontalLine: (_) =>
                FlLine(color: colors.outline, strokeWidth: 1),
          ),
          borderData: FlBorderData(
            border: Border.symmetric(
              horizontal: BorderSide(color: colors.outline),
            ),
          ),
          titlesData: FlTitlesData(
            topTitles: const AxisTitles(),
            leftTitles: isRtl ? const AxisTitles() : valueTitles,
            rightTitles: isRtl ? valueTitles : const AxisTitles(),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 28,
                interval: 1,
                getTitlesWidget: (value, meta) {
                  final i = value.round();
                  if (value != i || i < 0 || i >= data.length) {
                    return const SizedBox.shrink();
                  }
                  if (!labelled(i)) return const SizedBox.shrink();
                  return SideTitleWidget(
                    meta: meta,
                    child: Text(monthLabel(data[i].month), style: labelStyle),
                  );
                },
              ),
            ),
          ),
          lineTouchData: LineTouchData(
            touchTooltipData: LineTouchTooltipData(
              getTooltipColor: (_) => colors.surfaceSolid,
              tooltipBorder: BorderSide(color: colors.outline),
              tooltipBorderRadius: BorderRadius.circular(8),
              fitInsideHorizontally: true,
              fitInsideVertically: true,
              getTooltipItems: (spots) => [
                for (final spot in spots)
                  LineTooltipItem(
                    '${monthLabel(data[spot.x.round()].month)}\n',
                    TextStyle(color: colors.textSecondary, fontSize: 12),
                    children: [
                      TextSpan(
                        text: valueLabel(spot.y),
                        style: TextStyle(
                          color: colors.textPrimary,
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
          lineBarsData: [
            LineChartBarData(
              spots: [
                for (var i = 0; i < data.length; i++)
                  data[i].value == null
                      ? FlSpot.nullSpot
                      : FlSpot(i.toDouble(), data[i].value!),
              ],
              color: color,
              barWidth: 2,
              isStrokeCapRound: true,
              dotData: FlDotData(
                getDotPainter: (spot, percent, bar, index) =>
                    FlDotCirclePainter(
                      radius: 4,
                      color: color,
                      strokeWidth: 2,
                      strokeColor: colors.surfaceSolid,
                    ),
              ),
            ),
          ],
        ),
        duration: DsMotion.of(context, DsMotion.slow),
      ),
    );
  }
}

/// Round axis numbers: 2 or 3 steps of 1, 2, 2.5 or 5 times a power of
/// ten, with a little room around the values and never below zero.
(double, double, double) niceScale(double low, double high) {
  var lo = low;
  var hi = high;
  if (hi - lo < 1e-9) {
    // One value, or all the same: centre it.
    final pad = math.max(hi.abs() * 0.1, 0.5);
    lo -= pad;
    hi += pad;
  }
  final raw = (hi - lo) / 2;
  final magnitude = math
      .pow(10, (math.log(raw) / math.ln10).floor())
      .toDouble();
  final step = [
    1.0,
    2.0,
    2.5,
    5.0,
    10.0,
  ].map((m) => m * magnitude).firstWhere((s) => s >= raw);
  var minY = (lo / step).floor() * step;
  var maxY = (hi / step).ceil() * step;
  if (minY == lo && minY - step >= 0) minY -= step;
  if (maxY == hi) maxY += step;
  if (minY < 0) minY = 0;
  return (minY, maxY, step);
}

/// Decimals that show every line of a grid with this [step] exactly:
/// 0 for 20, 1 for 2.5 or 0.5, 2 for 0.25.
int stepDecimals(double step) {
  for (var d = 0; d < 3; d++) {
    final scaled = step * math.pow(10, d);
    if ((scaled - scaled.roundToDouble()).abs() < 1e-9) return d;
  }
  return 3;
}
