import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/format/app_formatters.dart';
import '../../core/l10n/labels.dart';
import '../../core/theme/ds_colors.dart';
import '../../core/theme/tokens.dart';
import '../../core/theme/typography.dart';
import '../../core/widgets/ds_card.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/illustration.dart';
import '../../core/widgets/spending_bar_chart.dart';
import '../../core/widgets/spending_donut.dart';
import '../../core/widgets/stat_chip.dart';
import '../../core/widgets/trend_line_chart.dart';
import '../../l10n/gen/app_localizations.dart';
import '../logs/log_form.dart';
import 'report_data.dart';

/// Totals, trends and where the money went, for one vehicle or all, over
/// a chosen period. Every number comes from the logs each time.
class ReportsScreen extends ConsumerStatefulWidget {
  const ReportsScreen({super.key});

  @override
  ConsumerState<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends ConsumerState<ReportsScreen> {
  String? _vehicleId;
  ReportPeriod _period = ReportPeriod.last6Months;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final f = ref.watch(formattersProvider);
    final text = Theme.of(context).textTheme;
    final vehicles = ref.watch(vehiclesProvider).value ?? const [];
    final numbers = ref.watch(numbersProvider).value;
    final calendar = ref.watch(localCalendarProvider);
    final thisMonth = calendar.monthOf(ref.watch(clockProvider)().toUtc());

    final title = Padding(
      padding: const EdgeInsets.fromLTRB(
        DsSpacing.page,
        DsSpacing.md,
        DsSpacing.page,
        DsSpacing.sm,
      ),
      child: Text(l.navReports, style: text.headlineMedium),
    );
    if (numbers == null) {
      return SafeArea(bottom: false, child: Column(children: [title]));
    }

    final vehicleId = vehicles.any((v) => v.id == _vehicleId)
        ? _vehicleId
        : null;
    final anyCosts = numbers.ledger.costs.any(
      (c) => vehicleId == null || c.vehicleId == vehicleId,
    );

    final filters = [
      if (vehicles.length > 1) ...[
        ChipStrip<String?>(
          options: [null, for (final v in vehicles) v.id],
          selected: vehicleId,
          label: (id) => id == null
              ? l.allVehicles
              : vehicles.firstWhere((v) => v.id == id).name,
          onSelected: (id) => setState(() => _vehicleId = id),
        ),
        const SizedBox(height: DsSpacing.xs),
      ],
      ChipStrip<ReportPeriod>(
        options: ReportPeriod.values,
        selected: _period,
        label: (p) => f.digits(_periodLabel(l, p)),
        onSelected: (p) => setState(() => _period = p),
      ),
      const SizedBox(height: DsSpacing.sm),
    ];

    final Widget body;
    if (!anyCosts) {
      body = EmptyState(
        drawing: Drawing.chart,
        title: l.reportsEmptyTitle,
        body: l.reportsEmptyBody,
      );
    } else {
      final data = ReportData(
        numbers,
        vehicleId: vehicleId,
        range: ReportRange.of(_period, thisMonth),
      );
      final hasSpend = data.totals.totalMinor > 0;
      body = ListView(
        padding: const EdgeInsets.fromLTRB(
          DsSpacing.page,
          0,
          DsSpacing.page,
          DsSpacing.navClearance,
        ),
        children: [
          _SummaryCard(data: data),
          if (hasSpend) ...[
            const SizedBox(height: DsSpacing.md),
            _DonutCard(data: data),
            const SizedBox(height: DsSpacing.md),
            _MonthlyCard(data: data),
          ],
          const SizedBox(height: DsSpacing.md),
          _CostTrendCard(data: data),
          const SizedBox(height: DsSpacing.md),
          _MileageTrendCard(data: data),
          if (data.years.isNotEmpty) ...[
            const SizedBox(height: DsSpacing.md),
            _YearlyCard(data: data),
          ],
        ],
      );
    }

    return SafeArea(
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          title,
          if (anyCosts) ...filters,
          Expanded(child: body),
        ],
      ),
    );
  }
}

String _periodLabel(AppLocalizations l, ReportPeriod p) => switch (p) {
  ReportPeriod.last6Months => l.periodLast6Months,
  ReportPeriod.last12Months => l.periodLast12Months,
  ReportPeriod.thisYear => l.periodThisYear,
  ReportPeriod.lastYear => l.periodLastYear,
};

String _sliceLabel(AppLocalizations l, ReportSlice s) => switch (s) {
  ReportSlice.fuel => l.sliceFuel,
  ReportSlice.maintenance => l.sliceMaintenance,
  ReportSlice.insuranceTax => l.sliceInsuranceTax,
  ReportSlice.other => l.sliceOther,
};

Color _sliceColor(DsColors colors, ReportSlice s) => switch (s) {
  ReportSlice.fuel => colors.chartFuel,
  ReportSlice.maintenance => colors.chartMaintenance,
  ReportSlice.insuranceTax => colors.chartInsuranceTax,
  ReportSlice.other => colors.chartRest,
};

/// "Jul 2026 – Dec 2026", or one month alone.
String _rangeText(AppFormatters f, ReportRange range) {
  final from = f.monthYear(range.from.firstDay);
  if (range.from == range.to) return from;
  return '$from – ${f.monthYear(range.to.firstDay)}';
}

class _CardTitle extends StatelessWidget {
  const _CardTitle(this.title, {this.subtitle});

  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: DsSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: text.titleMedium),
          if (subtitle != null)
            Text(
              subtitle!,
              style: text.bodySmall?.copyWith(color: context.ds.textSecondary),
            ),
        ],
      ),
    );
  }
}

class _SummaryCard extends ConsumerWidget {
  const _SummaryCard({required this.data});

  final ReportData data;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final f = ref.watch(formattersProvider);
    final colors = context.ds;
    final text = Theme.of(context).textTheme;
    final unit = l.distanceShort(f.distanceUnit);
    final perKm = data.costPerKmMinor;
    final efficiency = data.efficiency;
    final excluded = data.totals.excludedCount;
    final secondary = text.bodySmall?.copyWith(color: colors.textSecondary);

    return DsCard(
      padding: const EdgeInsets.all(DsSpacing.lg - 2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l.reportSpent,
            style: text.labelLarge?.copyWith(color: colors.textSecondary),
          ),
          Text(_rangeText(f, data.range), style: secondary),
          const SizedBox(height: DsSpacing.xs),
          Text(
            f.money(data.totals.totalMinor),
            style: figureStyle(text.displaySmall!)
                .copyWith(color: colors.textPrimary),
          ),
          if (data.totals.totalMinor == 0)
            Text(l.reportNothingInPeriod, style: secondary),
          if (data.distanceM > 0)
            Text(
              l.reportDriven(f.distance(data.distanceM, unitLabel: unit)),
              style: secondary,
            ),
          const SizedBox(height: DsSpacing.md),
          Row(
            children: [
              Expanded(
                child: StatChip(
                  icon: Icons.route_rounded,
                  label: l.statCostPerDistance(unit),
                  value: perKm == null
                      ? l.valueUnknown
                      : f.costPerDistance(perKm),
                ),
              ),
              const SizedBox(width: DsSpacing.sm),
              Expanded(
                child: StatChip(
                  icon: Icons.local_gas_station_rounded,
                  label: l.statEfficiency,
                  value: efficiency == null
                      ? l.valueUnknown
                      : f.efficiencyFor(efficiency.kmPerUnit, efficiency.unit),
                ),
              ),
            ],
          ),
          if (excluded > 0) ...[
            const SizedBox(height: DsSpacing.sm),
            Text(f.digits(l.excludedRecords(excluded)), style: secondary),
          ],
        ],
      ),
    );
  }
}

class _DonutCard extends ConsumerWidget {
  const _DonutCard({required this.data});

  final ReportData data;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final f = ref.watch(formattersProvider);
    final colors = context.ds;
    return DsCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _CardTitle(l.reportWhereTitle),
          SpendingDonut(
            total: f.money(data.totals.totalMinor),
            money: f.money,
            percent: (p) => f.digits(l.reportPercent('$p')),
            underOnePercent: f.digits(l.reportPercentUnderOne),
            slices: [
              for (final s in ReportSlice.values)
                DonutSlice(
                  label: _sliceLabel(l, s),
                  amountMinor: data.slices[s]!,
                  color: _sliceColor(colors, s),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MonthlyCard extends ConsumerWidget {
  const _MonthlyCard({required this.data});

  final ReportData data;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final f = ref.watch(formattersProvider);
    final colors = context.ds;
    final text = Theme.of(context).textTheme;
    return DsCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _CardTitle(l.reportMonthlyTitle),
          SpendingBarChart(
            months: [
              for (final m in data.months)
                MonthSpend(
                  month: m.month.firstDay,
                  fuelMinor: m.totals.fuelMinor,
                  otherMinor: m.totals.otherMinor,
                ),
            ],
            monthLabel: f.shortMonth,
          ),
          const SizedBox(height: DsSpacing.sm),
          Wrap(
            spacing: DsSpacing.md,
            children: [
              ChartLegendDot(color: colors.chartFuel, label: l.legendFuel),
              ChartLegendDot(color: colors.chartOther, label: l.legendOther),
            ],
          ),
          const SizedBox(height: DsSpacing.sm),
          // The same numbers as rows, newest first.
          for (final m in data.months.reversed)
            _AmountRow(
              label: f.monthYear(m.month.firstDay),
              value: f.money(m.totals.totalMinor),
              muted: m.totals.totalMinor == 0,
              style: text.bodyMedium,
            ),
        ],
      ),
    );
  }
}

class _AmountRow extends StatelessWidget {
  const _AmountRow({
    required this.label,
    required this.value,
    this.detail,
    this.muted = false,
    this.style,
  });

  final String label;
  final String value;
  final String? detail;
  final bool muted;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final colors = context.ds;
    final text = Theme.of(context).textTheme;
    final color = muted ? colors.textSecondary : colors.textPrimary;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: DsSpacing.xxs + 1),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: style?.copyWith(color: color)),
                if (detail != null)
                  Text(
                    detail!,
                    style: text.bodySmall?.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: DsSpacing.sm),
          Text(
            value,
            style: figureStyle(
              style ?? text.bodyMedium!,
              weight: FontWeight.w600,
            ).copyWith(color: color),
          ),
        ],
      ),
    );
  }
}

class _NotEnoughData extends StatelessWidget {
  const _NotEnoughData();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: DsSpacing.md),
      child: Text(
        context.l10n.reportNotEnoughData,
        style: Theme.of(context).textTheme.bodyMedium
            ?.copyWith(color: context.ds.textSecondary),
      ),
    );
  }
}

class _CostTrendCard extends ConsumerWidget {
  const _CostTrendCard({required this.data});

  final ReportData data;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final f = ref.watch(formattersProvider);
    final colors = context.ds;
    final unit = l.distanceShort(f.distanceUnit);
    final months = data.range.months;
    final values = [
      for (final v in data.costPerKmByMonth)
        v == null ? null : f.costPerDistanceValue(v),
    ];
    final decimals = f.currency.displayDecimals == 0 ? 1 : 2;
    return DsCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _CardTitle(l.statCostPerDistance(unit), subtitle: f.currency.symbol),
          if (values.every((v) => v == null))
            const _NotEnoughData()
          else
            TrendLineChart(
              color: colors.chartFuel,
              monthLabel: f.shortMonth,
              axisLabel: (v, d) => f.number(v, decimals: d),
              valueLabel: (v) => f.moneyMajor(v, decimals: decimals),
              points: [
                for (var i = 0; i < months.length; i++)
                  TrendPoint(months[i].firstDay, values[i]),
              ],
            ),
        ],
      ),
    );
  }
}

class _MileageTrendCard extends ConsumerWidget {
  const _MileageTrendCard({required this.data});

  final ReportData data;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final f = ref.watch(formattersProvider);
    final colors = context.ds;
    final unit = data.efficiencyUnit;
    final months = data.range.months;
    return DsCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _CardTitle(
            l.statEfficiency,
            subtitle: unit == null ? null : f.efficiencyUnitLabel(unit),
          ),
          if (unit == null)
            const _NotEnoughData()
          else
            TrendLineChart(
              color: colors.chartFuel,
              monthLabel: f.shortMonth,
              axisLabel: (v, d) => f.number(v, decimals: d),
              valueLabel: (v) => f.ltr(
                '${f.number(v, decimals: 1)} '
                '${f.efficiencyUnitLabel(unit)}',
              ),
              points: [
                for (var i = 0; i < months.length; i++)
                  TrendPoint(
                    months[i].firstDay,
                    switch (data.efficiencyByMonth[i]) {
                      final e? => f.efficiencyValue(e.kmPerUnit, e.unit),
                      null => null,
                    },
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

class _YearlyCard extends ConsumerWidget {
  const _YearlyCard({required this.data});

  final ReportData data;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final f = ref.watch(formattersProvider);
    final text = Theme.of(context).textTheme;
    final unit = l.distanceShort(f.distanceUnit);
    return DsCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _CardTitle(l.reportYearlyTitle),
          for (final y in data.years)
            _AmountRow(
              label: f.digits('${y.year}'),
              value: f.money(y.totals.totalMinor),
              style: text.titleSmall,
              detail: switch (y.costPerKmMinor) {
                final perKm? => l.reportPerDistance(
                  f.costPerDistance(perKm),
                  unit,
                ),
                null => null,
              },
            ),
        ],
      ),
    );
  }
}
