import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../app/routes.dart';
import '../../core/format/app_formatters.dart';
import '../../core/l10n/labels.dart';
import '../../core/theme/ds_colors.dart';
import '../../core/theme/tokens.dart';
import '../../core/theme/typography.dart';
import '../../core/widgets/action_tile.dart';
import '../../core/widgets/count_up_text.dart';
import '../../core/widgets/ds_card.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/glass_surface.dart';
import '../../core/widgets/reminder_card.dart';
import '../../core/widgets/spending_bar_chart.dart';
import '../../core/widgets/stat_chip.dart';
import '../../core/widgets/vehicle_switcher_pill.dart';
import '../../domain/country/country_profile.dart';
import '../../domain/enums.dart';
import '../../l10n/gen/app_localizations.dart';
import '../vehicles/vehicle_switcher_sheet.dart';
import 'dashboard_snapshot.dart';

/// Answers three questions at a glance: what this vehicle costs, how efficient
/// it is, and what is due next.
class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final colors = context.ds;
    final snapshot = ref.watch(dashboardSnapshotProvider);
    final vehicle = switch (ref.watch(activeVehicleProvider)) {
      AsyncData(:final value) => value,
      _ => null,
    };

    final header = Padding(
      padding: const EdgeInsets.fromLTRB(
        DsSpacing.page,
        DsSpacing.xs,
        DsSpacing.page,
        DsSpacing.md,
      ),
      child: Row(
        children: [
          Flexible(
            child: VehicleSwitcherPill(
              name: vehicle?.name ?? l.defaultVehicleNameCar,
              plate: vehicle?.plate,
              type: vehicle?.type ?? VehicleType.car,
              onTap: () => showVehicleSwitcher(context, ref),
            ),
          ),
          const SizedBox(width: DsSpacing.sm),
          GlassSurface(
            child: IconButton(
              tooltip: l.settingsTitle,
              icon: const Icon(Icons.settings_rounded),
              color: colors.textPrimary,
              onPressed: () => context.push(AppRoutes.settings),
            ),
          ),
        ],
      ),
    );

    return Stack(
      children: [
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: 340,
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [colors.heroGlowStart, colors.heroGlowEnd],
              ),
            ),
          ),
        ),
        SafeArea(
          bottom: false,
          child: snapshot.isEmpty
              ? Column(
                  children: [
                    header,
                    Expanded(
                      child: EmptyState(
                        icon: Icons.local_gas_station_rounded,
                        title: l.emptyDashboardTitle,
                        body: l.emptyDashboardBody,
                        actionLabel: l.addFuelTitle,
                        onAction: () => context.push(AppRoutes.addFuel),
                      ),
                    ),
                  ],
                )
              : ListView(
                  padding: const EdgeInsets.only(
                    bottom: DsSpacing.navClearance,
                  ),
                  children: [
                    header,
                    _Section(child: _HeroCard(snapshot: snapshot)),
                    if (snapshot.dueNext.isNotEmpty) ...[
                      _Section(
                        padTop: DsSpacing.md,
                        child: SectionHeader(
                          title: l.dueNextTitle,
                          actionLabel: l.actionSeeAll,
                          onAction: () => context.go(AppRoutes.reminders),
                        ),
                      ),
                      _DueNextRow(items: snapshot.dueNext),
                    ],
                    _Section(
                      padTop: DsSpacing.md,
                      child: DsCard(
                        padding: const EdgeInsets.symmetric(
                          horizontal: DsSpacing.xs,
                          vertical: DsSpacing.sm,
                        ),
                        child: QuickLogRow(actions: quickLogActions(context)),
                      ),
                    ),
                    _Section(
                      padTop: DsSpacing.md,
                      child: _SpendingCard(snapshot: snapshot),
                    ),
                    _Section(
                      padTop: DsSpacing.md,
                      child: _RecentCard(items: snapshot.recent),
                    ),
                    if (snapshot.fuelPrice != null)
                      _Section(
                        padTop: DsSpacing.md,
                        child: _FuelPriceChip(price: snapshot.fuelPrice!),
                      ),
                  ],
                ),
        ),
      ],
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.child, this.padTop = 0});

  final Widget child;
  final double padTop;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.fromLTRB(DsSpacing.page, padTop, DsSpacing.page, 0),
    child: child,
  );
}

class _HeroCard extends ConsumerWidget {
  const _HeroCard({required this.snapshot});

  final DashboardSnapshot snapshot;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final f = ref.watch(formattersProvider);
    final colors = context.ds;
    final text = Theme.of(context).textTheme;
    final change = snapshot.changeRatio;
    final distanceUnit = l.distanceShort(f.distanceUnit);
    // Cost per km (or per mile) in major units; small values need decimals.
    final costPerDistance =
        snapshot.costPerKmMinor /
        f.currency.minorPerMajor /
        f.distanceValue(1000);
    final costDecimals = f.currency.displayDecimals == 0 ? 1 : 2;

    return DsCard(
      padding: const EdgeInsets.all(DsSpacing.lg - 2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l.dashboardSpentThisMonth,
                  style: text.labelLarge?.copyWith(color: colors.textSecondary),
                ),
              ),
              if (snapshot.isSample) SampleBadge(label: l.sampleDataBadge),
            ],
          ),
          const SizedBox(height: DsSpacing.xs),
          CountUpText(
            value: f.currency.toMajor(snapshot.monthSpendMinor),
            format: (v) => f.moneyMajor(v),
            style: figureStyle(text.displaySmall!)
                .copyWith(color: colors.textPrimary),
          ),
          const SizedBox(height: DsSpacing.xs),
          ChangeBadge(
            label: l.dashboardVsLastMonth(f.percentChange(change)),
            isIncrease: change > 0,
          ),
          const SizedBox(height: DsSpacing.md),
          Row(
            children: [
              Expanded(
                child: StatChip(
                  icon: Icons.route_rounded,
                  label: l.statCostPerDistance(distanceUnit),
                  value: f.moneyMajor(costPerDistance, decimals: costDecimals),
                ),
              ),
              const SizedBox(width: DsSpacing.sm),
              Expanded(
                child: StatChip(
                  icon: Icons.local_gas_station_rounded,
                  label: l.statEfficiency,
                  value: f.efficiency(snapshot.kmPerLitre),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DueNextRow extends ConsumerWidget {
  const _DueNextRow({required this.items});

  final List<DueItem> items;

  static IconData _icon(ReminderKind kind) => switch (kind) {
    ReminderKind.oilChange => Icons.oil_barrel_rounded,
    ReminderKind.service => Icons.build_rounded,
    ReminderKind.insurance => Icons.shield_rounded,
    ReminderKind.tokenTax || ReminderKind.registration => Icons.receipt_rounded,
    ReminderKind.custom => Icons.event_rounded,
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final f = ref.watch(formattersProvider);

    String dueText(DueItem item) {
      if (item.status == DueStatus.overdue) return l.dueOverdue;
      if (item.remainingM != null) {
        return l.dueInDistance(
          f.distance(
            item.remainingM!,
            unitLabel: l.distanceShort(f.distanceUnit),
          ),
        );
      }
      return f.digits(l.dueInDays(item.remainingDays ?? 0));
    }

    final cards = [
      for (final item in items)
        (title: l.reminder(item.kind), dueText: dueText(item)),
    ];

    return SizedBox(
      // Grows with the phone's text size instead of clipping.
      height: ReminderCard.heightFor(context, cards),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: DsSpacing.page),
        itemCount: items.length,
        separatorBuilder: (context, index) =>
            const SizedBox(width: DsSpacing.sm),
        itemBuilder: (context, index) {
          final item = items[index];
          return ReminderCard(
            title: cards[index].title,
            dueText: cards[index].dueText,
            progress: item.progress,
            status: item.status,
            icon: _icon(item.kind),
            onTap: () => context.go(AppRoutes.reminders),
          );
        },
      ),
    );
  }
}

class _SpendingCard extends ConsumerWidget {
  const _SpendingCard({required this.snapshot});

  final DashboardSnapshot snapshot;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final f = ref.watch(formattersProvider);
    final colors = context.ds;
    return DsCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(title: f.digits(l.spendingTitle)),
          const SizedBox(height: DsSpacing.xs),
          Wrap(
            spacing: DsSpacing.md,
            children: [
              ChartLegendDot(color: colors.chartFuel, label: l.legendFuel),
              ChartLegendDot(color: colors.chartOther, label: l.legendOther),
            ],
          ),
          const SizedBox(height: DsSpacing.md),
          SpendingBarChart(months: snapshot.months, monthLabel: f.shortMonth),
        ],
      ),
    );
  }
}

class _RecentCard extends ConsumerWidget {
  const _RecentCard({required this.items});

  final List<ActivityItem> items;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final f = ref.watch(formattersProvider);
    final naming = ref.watch(countryProfileProvider).expenseNaming;
    return DsCard(
      padding: const EdgeInsets.fromLTRB(
        DsSpacing.md + 4,
        DsSpacing.sm,
        DsSpacing.md + 4,
        DsSpacing.xs,
      ),
      child: Column(
        children: [
          SectionHeader(
            title: l.recentActivityTitle,
            actionLabel: l.actionSeeAll,
            onAction: () => context.go(AppRoutes.history),
          ),
          for (final item in items.take(5))
            _ActivityRow(item: item, l: l, f: f, naming: naming),
        ],
      ),
    );
  }
}

class _ActivityRow extends StatelessWidget {
  const _ActivityRow({
    required this.item,
    required this.l,
    required this.f,
    required this.naming,
  });

  final ExpenseNaming naming;

  final ActivityItem item;
  final AppLocalizations l;
  final AppFormatters f;

  @override
  Widget build(BuildContext context) {
    final colors = context.ds;
    final text = Theme.of(context).textTheme;
    final (IconData icon, String title) = switch (item) {
      FuelActivity(:final fuelType, :final quantityMilli) => (
        Icons.local_gas_station_rounded,
        '${l.fuel(fuelType)} · ${f.number(quantityMilli / 1000, decimals: 1)} '
            '${l.energyUnit(fuelType.unit)}',
      ),
      ExpenseActivity(:final category) => (
        category == ExpenseCategory.service
            ? Icons.build_rounded
            : Icons.receipt_long_rounded,
        l.expenseCategory(category, naming: naming),
      ),
    };

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: DsSpacing.xs),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: colors.surfaceMuted,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 20, color: colors.textSecondary),
          ),
          const SizedBox(width: DsSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: text.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                ),
                Text(
                  f.dayMonth(item.date),
                  style: text.bodySmall?.copyWith(color: colors.textSecondary),
                ),
              ],
            ),
          ),
          const SizedBox(width: DsSpacing.xs),
          Text(
            f.money(item.amountMinor),
            style: figureStyle(text.bodyMedium!, weight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

class _FuelPriceChip extends ConsumerWidget {
  const _FuelPriceChip({required this.price});

  final FuelPrice price;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final f = ref.watch(formattersProvider);
    final colors = context.ds;
    final label = l.fuelPriceToday(
      l.fuel(price.fuelType),
      f.unitPrice(price.priceMilli, l.energyUnit(price.fuelType.unit)),
    );
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: colors.surfaceSolid,
          borderRadius: BorderRadius.circular(DsRadii.pill),
          border: Border.all(color: colors.outline),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.local_gas_station_outlined,
              size: 16,
              color: colors.brand,
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                style: Theme.of(context).textTheme.labelMedium,
              ),
            ),
            const SizedBox(width: 6),
            Text(
              '· ${f.dayMonth(price.date)}',
              style: Theme.of(context).textTheme.labelSmall
                  ?.copyWith(color: colors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}
