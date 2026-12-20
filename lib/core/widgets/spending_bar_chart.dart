import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/ds_colors.dart';
import '../theme/tokens.dart';

class MonthSpend {
  const MonthSpend({
    required this.month,
    required this.fuelMinor,
    required this.otherMinor,
  });

  final DateTime month;
  final int fuelMinor;
  final int otherMinor;

  int get totalMinor => fuelMinor + otherMinor;
}

/// Months as stacked bars: fuel at the bottom, other costs on top.
/// In right-to-left languages the time axis runs right to left.
class SpendingBarChart extends StatelessWidget {
  const SpendingBarChart({
    super.key,
    required this.months,
    required this.monthLabel,
    this.height = 168,
  });

  final List<MonthSpend> months;
  final String Function(DateTime month) monthLabel;
  final double height;

  @override
  Widget build(BuildContext context) {
    final colors = context.ds;
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final data = isRtl ? months.reversed.toList() : months;
    final maxTotal = data.fold<int>(0, (m, e) => math.max(m, e.totalMinor));
    // Up to 6 months every bar is labelled; beyond that every other one,
    // always including the latest, and the bars get thinner.
    final latest = isRtl ? 0 : data.length - 1;
    bool labelled(int i) => data.length <= 6 || (latest - i).isEven;
    final barWidth = data.length <= 6 ? 20.0 : 12.0;
    final labelStyle = Theme.of(context).textTheme.labelSmall
        ?.copyWith(color: colors.textSecondary);

    return SizedBox(
      height: height,
      child: BarChart(
        BarChartData(
          maxY: maxTotal == 0 ? 1 : maxTotal * 1.1,
          alignment: BarChartAlignment.spaceAround,
          barTouchData: const BarTouchData(enabled: false),
          gridData: const FlGridData(show: false),
          borderData: FlBorderData(show: false),
          titlesData: FlTitlesData(
            leftTitles: const AxisTitles(),
            rightTitles: const AxisTitles(),
            topTitles: const AxisTitles(),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 30,
                getTitlesWidget: (value, meta) {
                  final index = value.toInt();
                  if (index < 0 || index >= data.length || !labelled(index)) {
                    return const SizedBox.shrink();
                  }
                  return Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      monthLabel(data[index].month),
                      style: labelStyle,
                    ),
                  );
                },
              ),
            ),
          ),
          barGroups: [
            for (var i = 0; i < data.length; i++)
              BarChartGroupData(
                x: i,
                barRods: [
                  BarChartRodData(
                    toY: data[i].totalMinor.toDouble(),
                    width: barWidth,
                    color: Colors.transparent,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(6),
                      bottom: Radius.circular(2),
                    ),
                    rodStackItems: [
                      BarChartRodStackItem(
                        0,
                        data[i].fuelMinor.toDouble(),
                        colors.chartFuel,
                      ),
                      BarChartRodStackItem(
                        data[i].fuelMinor.toDouble(),
                        data[i].totalMinor.toDouble(),
                        colors.chartOther,
                      ),
                    ],
                  ),
                ],
              ),
          ],
        ),
        duration: DsMotion.of(context, DsMotion.slow),
      ),
    );
  }
}

class ChartLegendDot extends StatelessWidget {
  const ChartLegendDot({super.key, required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: Theme.of(context).textTheme.labelMedium
              ?.copyWith(color: context.ds.textSecondary),
        ),
      ],
    );
  }
}
