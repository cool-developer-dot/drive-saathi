import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../app/routes.dart';
import '../../core/l10n/labels.dart';
import '../../core/theme/ds_colors.dart';
import '../../core/theme/tokens.dart';
import '../../core/theme/typography.dart';
import '../../core/widgets/action_tile.dart';
import '../../core/widgets/count_up_text.dart';
import '../../core/widgets/ds_card.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/glass_surface.dart';
import '../../core/widgets/illustration.dart';
import '../../core/widgets/reminder_card.dart';
import '../../core/widgets/spending_bar_chart.dart';
import '../../core/widgets/stat_chip.dart';
import '../../core/widgets/vehicle_switcher_pill.dart';
import '../../data/db/app_database.dart';
import '../../data/repositories/history_repository.dart';
import '../../domain/enums.dart';
import '../../domain/first_estimate.dart';
import '../../domain/local_calendar.dart';
import '../../domain/numbers.dart';
import '../../domain/remote_values.dart';
import '../ads/ad_banner.dart';
import '../history/history_screen.dart';
import '../reminders/reminder_text.dart';
import '../vehicles/vehicle_actions.dart';
import '../vehicles/vehicle_switcher_sheet.dart';

/// What the dashboard shows for one vehicle, all worked out from its logs.
class DashboardData {
  DashboardData({
    required this.numbers,
    required this.vehicleId,
    required this.thisMonth,
  });

  final Numbers numbers;
  final String vehicleId;
  final MonthKey thisMonth;

  /// The chart's six months; cost per km and mileage use the same window.
  MonthKey get windowStart => thisMonth.plus(-5);

  late final PeriodTotals month = numbers.month(
    thisMonth,
    vehicleId: vehicleId,
  );
  late final PeriodTotals lastMonth = numbers.month(
    thisMonth.plus(-1),
    vehicleId: vehicleId,
  );
  late final PeriodTotals window = numbers.totals(
    vehicleId: vehicleId,
    from: windowStart,
    to: thisMonth,
  );
  late final List<MonthTotals> months = numbers.monthly(
    vehicleId: vehicleId,
    last: thisMonth,
  );
  late final double? costPerKmMinor = numbers.costPerKmMinor(
    vehicleId: vehicleId,
    from: windowStart,
    to: thisMonth,
  );
  late final Efficiency? efficiency = numbers.efficiency(
    vehicleId: vehicleId,
    from: windowStart,
    to: thisMonth,
  );
  late final int fillUps = numbers.fillUpCount(vehicleId: vehicleId);
  late final int fullTanks = numbers.fullTankCount(vehicleId: vehicleId);

  /// Anything spent, in any currency, at any time.
  late final bool hasCosts = numbers.ledger.costs.any(
    (c) => c.vehicleId == vehicleId,
  );

  /// Change against last month, or null when last month had nothing.
  double? get change => lastMonth.totalMinor == 0
      ? null
      : (month.totalMinor - lastMonth.totalMinor) / lastMonth.totalMinor;
}

/// Answers three questions at a glance: what this vehicle costs, how
/// efficient it is, and what is due next.
class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final colors = context.ds;
    final vehicleValue = ref.watch(activeVehicleProvider);
    final vehicle = vehicleValue.value;
    final vehicles = ref.watch(vehiclesProvider).value ?? const <Vehicle>[];
    final numbers = ref.watch(numbersProvider).value;
    final now = ref.watch(clockProvider)();
    final calendar = ref.watch(localCalendarProvider);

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
              onSwipe: vehicle == null || vehicles.length < 2
                  ? null
                  : (step) {
                      final i = vehicles.indexWhere((v) => v.id == vehicle.id);
                      useVehicle(ref, vehicles[(i + step) % vehicles.length]);
                    },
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

    final Widget body;
    if (vehicleValue is AsyncData && vehicle == null) {
      body = Column(
        children: [
          header,
          Expanded(
            child: EmptyState(
              drawing: Drawing.garage,
              title: l.vehiclesEmptyTitle,
              body: l.vehiclesEmptyBody,
              actionLabel: l.actionAddVehicle,
              onAction: () => openAddVehicle(context, ref),
            ),
          ),
        ],
      );
    } else if (vehicle == null || numbers == null) {
      body = Column(children: [header]);
    } else {
      final data = DashboardData(
        numbers: numbers,
        vehicleId: vehicle.id,
        thisMonth: calendar.monthOf(now.toUtc()),
      );
      body = ListView(
        padding: const EdgeInsets.only(bottom: DsSpacing.navClearance),
        children: [
          header,
          _FuelPriceChip(fuel: vehicle.primaryFuel),
          if (data.fillUps == 0)
            _Section(child: _FirstFillUpCard(vehicle: vehicle)),
          if (data.hasCosts)
            _Section(
              padTop: data.fillUps == 0 ? DsSpacing.md : 0,
              child: _HeroCard(data: data),
            ),
          _DueNext(vehicleId: vehicle.id),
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
          if (data.window.totalMinor > 0)
            _Section(
              padTop: DsSpacing.md,
              child: _SpendingCard(data: data),
            ),
          _Recent(vehicle: vehicle),
          // Never near the numbers, and not before there is anything here.
          if (data.hasCosts) const AdBanner(place: AdPlace.dashboard),
        ],
      );
    }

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
        SafeArea(bottom: false, child: body),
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

/// Today's price of this vehicle's fuel and the day it last changed. Only
/// where the price is known.
class _FuelPriceChip extends ConsumerWidget {
  const _FuelPriceChip({required this.fuel});

  final FuelType fuel;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final price = ref.watch(officialFuelPriceProvider(fuel));
    if (price == null) return const SizedBox.shrink();
    final l = context.l10n;
    final f = ref.watch(formattersProvider);
    final colors = context.ds;
    final text = Theme.of(context).textTheme;
    final day = price.since;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        DsSpacing.page,
        0,
        DsSpacing.page,
        DsSpacing.md,
      ),
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: DsSpacing.sm,
            vertical: DsSpacing.xs - 2,
          ),
          decoration: BoxDecoration(
            color: colors.surfaceSolid,
            borderRadius: BorderRadius.circular(DsRadii.pill),
            border: Border.all(color: colors.outline),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.local_gas_station_rounded,
                size: 18,
                color: colors.brand,
              ),
              const SizedBox(width: DsSpacing.xs),
              Flexible(
                child: Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text:
                            '${l.fuel(fuel)} · '
                            '${f.unitPrice(price.priceMilli, l.energyUnit(fuel.unit))}',
                        style: text.labelLarge,
                      ),
                      TextSpan(
                        text:
                            '  ${l.fuelPriceSince(f.dayMonth(DateTime(day.year, day.month, day.day)))}',
                        style: text.labelMedium?.copyWith(
                          color: colors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Shown until the first fill-up is saved, with a rough idea of the monthly
/// fuel cost where the fuel price is known.
class _FirstFillUpCard extends ConsumerWidget {
  const _FirstFillUpCard({required this.vehicle});

  final Vehicle vehicle;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final f = ref.watch(formattersProvider);
    final price = ref.watch(officialFuelPriceProvider(vehicle.primaryFuel));
    final estimate = price == null
        ? null
        : FirstEstimate.of(
            type: vehicle.type,
            fuel: vehicle.primaryFuel,
            priceMilli: price.priceMilli,
            minorPerMajor: f.currency.minorPerMajor,
          );
    final colors = context.ds;
    final text = Theme.of(context).textTheme;
    return DsCard(
      padding: const EdgeInsets.all(DsSpacing.lg - 2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: colors.brand.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.local_gas_station_rounded, color: colors.brand),
          ),
          const SizedBox(height: DsSpacing.sm),
          Text(l.emptyDashboardTitle, style: text.titleLarge),
          const SizedBox(height: DsSpacing.xs),
          Text(
            l.emptyDashboardBody,
            style: text.bodyMedium?.copyWith(color: colors.textSecondary),
          ),
          if (estimate != null) ...[
            const SizedBox(height: DsSpacing.md),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(DsSpacing.sm),
              decoration: BoxDecoration(
                color: colors.surfaceMuted,
                borderRadius: BorderRadius.circular(DsRadii.chip + 2),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l.firstEstimate(f.money(estimate.costMinor)),
                    style: text.titleSmall,
                  ),
                  const SizedBox(height: DsSpacing.xxs),
                  Text(
                    l.firstEstimateBasis(
                      f.distance(
                        estimate.kmPerMonth * 1000,
                        unitLabel: l.distanceShort(f.distanceUnit),
                      ),
                      f.efficiencyFor(estimate.kmPerUnit, estimate.unit),
                    ),
                    style: text.bodySmall?.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: DsSpacing.md),
          FilledButton.icon(
            onPressed: () => context.push(AppRoutes.addFuel),
            icon: const Icon(Icons.add_rounded),
            label: Text(l.addFuelTitle),
          ),
        ],
      ),
    );
  }
}

class _HeroCard extends ConsumerWidget {
  const _HeroCard({required this.data});

  final DashboardData data;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final f = ref.watch(formattersProvider);
    final colors = context.ds;
    final text = Theme.of(context).textTheme;
    final change = data.change;
    final distanceUnit = l.distanceShort(f.distanceUnit);

    final perKm = data.costPerKmMinor;
    final costValue = perKm == null ? l.valueUnknown : f.costPerDistance(perKm);
    final efficiency = data.efficiency;
    final String? mileageHint = efficiency != null || data.fillUps == 0
        ? null
        : data.fullTanks == 0
        ? l.dashboardMileageNeedsFull
        : l.dashboardMileageAfterNextFull;
    final excluded = data.window.excludedCount;

    return DsCard(
      padding: const EdgeInsets.all(DsSpacing.lg - 2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l.dashboardSpentThisMonth,
            style: text.labelLarge?.copyWith(color: colors.textSecondary),
          ),
          const SizedBox(height: DsSpacing.xs),
          CountUpText(
            value: f.currency.toMajor(data.month.totalMinor),
            format: (v) => f.moneyMajor(v),
            style: figureStyle(text.displaySmall!)
                .copyWith(color: colors.textPrimary),
          ),
          if (change != null) ...[
            const SizedBox(height: DsSpacing.xs),
            ChangeBadge(
              label: l.dashboardVsLastMonth(f.percentChange(change)),
              isIncrease: change > 0,
            ),
          ],
          const SizedBox(height: DsSpacing.md),
          Row(
            children: [
              Expanded(
                child: StatChip(
                  icon: Icons.route_rounded,
                  label: l.statCostPerDistance(distanceUnit),
                  value: costValue,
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
          if (mileageHint != null) ...[
            const SizedBox(height: DsSpacing.sm),
            Text(
              mileageHint,
              style: text.bodySmall?.copyWith(color: colors.textSecondary),
            ),
          ],
          if (excluded > 0) ...[
            const SizedBox(height: DsSpacing.xs),
            Text(
              f.digits(l.excludedRecords(excluded)),
              style: text.bodySmall?.copyWith(color: colors.textSecondary),
            ),
          ],
        ],
      ),
    );
  }
}

/// Up to three reminders that come due next: amber when due soon, red
/// when overdue.
class _DueNext extends ConsumerWidget {
  const _DueNext({required this.vehicleId});

  final String vehicleId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final f = ref.watch(formattersProvider);
    final views = [
      for (final v
          in ref.watch(reminderViewsProvider).value ?? const <ReminderView>[])
        if (v.vehicle.id == vehicleId && v.status.isDue) v,
    ].take(3).toList();
    if (views.isEmpty) return const SizedBox.shrink();

    final cards = [
      for (final v in views)
        (
          title: l.reminderTitle(v.info),
          dueText: l.reminderDueText(v.status, f) ?? '',
        ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Section(
          padTop: DsSpacing.md,
          child: SectionHeader(
            title: l.dueNextTitle,
            actionLabel: l.actionSeeAll,
            onAction: () => context.go(AppRoutes.reminders),
          ),
        ),
        SizedBox(
          // Grows with the phone's text size instead of clipping.
          height: ReminderCard.heightFor(context, cards),
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: DsSpacing.page),
            itemCount: views.length,
            separatorBuilder: (context, index) =>
                const SizedBox(width: DsSpacing.sm),
            itemBuilder: (context, index) {
              final v = views[index];
              return ReminderCard(
                title: cards[index].title,
                dueText: cards[index].dueText,
                progress: v.status.progress,
                status: v.status.dueStatus,
                icon: reminderIcon(v.info.kind),
                onTap: () => context.go(AppRoutes.openReminder(v.row.id)),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _SpendingCard extends ConsumerWidget {
  const _SpendingCard({required this.data});

  final DashboardData data;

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
        ],
      ),
    );
  }
}

/// The last five entries of this vehicle.
class _Recent extends ConsumerWidget {
  const _Recent({required this.vehicle});

  final Vehicle vehicle;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final entries = <LogEntry>[
      for (final e
          in ref.watch(historyProvider).value?.entries ?? const <LogEntry>[])
        if (e.vehicleId == vehicle.id) e,
    ].take(5).toList();
    if (entries.isEmpty) return const SizedBox.shrink();
    return _Section(
      padTop: DsSpacing.md,
      child: DsCard(
        padding: const EdgeInsets.fromLTRB(0, DsSpacing.sm, 0, DsSpacing.xs),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: DsSpacing.md + 4),
              child: SectionHeader(
                title: l.recentActivityTitle,
                actionLabel: l.actionSeeAll,
                onAction: () => context.go(AppRoutes.history),
              ),
            ),
            for (final entry in entries)
              HistoryRow(
                entry: entry,
                background: Colors.transparent,
                padding: const EdgeInsets.symmetric(
                  horizontal: DsSpacing.md + 4,
                  vertical: DsSpacing.xs,
                ),
                onTap: () => editLogEntry(context, entry),
              ),
          ],
        ),
      ),
    );
  }
}
