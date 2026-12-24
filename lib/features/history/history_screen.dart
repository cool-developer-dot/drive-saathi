import 'package:flutter/rendering.dart' show OverflowBoxFit;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../app/routes.dart';
import '../../core/l10n/labels.dart';
import '../../core/theme/ds_colors.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/illustration.dart';
import '../../core/widgets/option_sheet.dart';
import '../../core/widgets/undo_snack_bar.dart';
import '../../data/db/app_database.dart';
import '../../data/repositories/history_repository.dart';
import '../../data/repositories/soft_delete.dart';
import '../../domain/country/country_profile.dart';
import '../../domain/country/currency.dart';
import '../../domain/enums.dart';
import '../../domain/remote_values.dart';
import '../../l10n/gen/app_localizations.dart';
import '../ads/ad_banner.dart';
import '../vehicles/vehicle_actions.dart';

/// Opens the form that saved [entry], to edit it.
void editLogEntry(BuildContext context, LogEntry entry) {
  final form = switch (entry) {
    FuelEntryRow() => AppRoutes.addFuel,
    ExpenseEntryRow() => AppRoutes.addExpense,
    ServiceEntryRow() => AppRoutes.addService,
    OdometerEntryRow() => AppRoutes.addOdometer,
  };
  context.push(AppRoutes.edit(form, entry.id));
}

enum HistoryFilter { all, fuel, expenses, service, odometer }

extension on HistoryFilter {
  bool matches(LogEntry entry) => switch (this) {
    HistoryFilter.all => true,
    HistoryFilter.fuel => entry is FuelEntryRow,
    HistoryFilter.expenses => entry is ExpenseEntryRow,
    HistoryFilter.service => entry is ServiceEntryRow,
    HistoryFilter.odometer => entry is OdometerEntryRow,
  };

  String label(AppLocalizations l) => switch (this) {
    HistoryFilter.all => l.filterAll,
    HistoryFilter.fuel => l.quickFuel,
    HistoryFilter.expenses => l.filterExpenses,
    HistoryFilter.service => l.quickService,
    HistoryFilter.odometer => l.quickOdometer,
  };
}

/// Every log, grouped by month, newest first. Swipe towards the end to
/// edit and towards the start to delete; both follow the reading direction.
class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  HistoryFilter _filter = HistoryFilter.all;
  String? _vehicleId;

  /// Rows swiped away whose deletion the database has not reported yet; a
  /// dismissed row must leave the list at once.
  final _hidden = <String>{};
  final _adKey = GlobalKey();

  Future<void> _pickVehicle(List<Vehicle> vehicles) async {
    final l = context.l10n;
    const all = '';
    final picked = await showOptionSheet<String>(
      context,
      title: l.navVehicles,
      options: [
        SheetOption(all, l.allVehicles),
        for (final v in vehicles) SheetOption(v.id, v.name, subtitle: v.plate),
      ],
      selected: _vehicleId ?? all,
    );
    if (picked == null || !mounted) return;
    setState(() => _vehicleId = picked == all ? null : picked);
  }

  void _edit(LogEntry entry) => editLogEntry(context, entry);

  Future<void> _delete(LogEntry entry) async {
    final l = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _hidden.add(entry.id));
    HapticFeedback.mediumImpact();

    final Deletion? deletion;
    final Future<void> Function(Deletion) restore;
    switch (entry) {
      case FuelEntryRow():
        final repo = ref.read(fuelLogRepositoryProvider);
        deletion = await repo.delete(entry.id);
        restore = repo.restore;
      case ExpenseEntryRow():
        final repo = ref.read(expenseRepositoryProvider);
        deletion = await repo.delete(entry.id);
        restore = repo.restore;
      case ServiceEntryRow():
        final repo = ref.read(serviceRepositoryProvider);
        deletion = await repo.delete(entry.id);
        restore = repo.restore;
      case OdometerEntryRow():
        final repo = ref.read(odometerRepositoryProvider);
        deletion = await repo.delete(entry.id);
        restore = repo.restore;
    }
    if (deletion == null) return;
    showUndoSnackBar(
      messenger,
      message: l.logDeleted,
      undoLabel: l.actionUndo,
      onUndo: () async {
        await restore(deletion!);
        if (mounted) setState(() => _hidden.remove(entry.id));
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final text = Theme.of(context).textTheme;
    final data = switch (ref.watch(historyProvider)) {
      AsyncData(:final value) => value,
      _ => null,
    };

    final title = Padding(
      padding: const EdgeInsets.fromLTRB(
        DsSpacing.page,
        DsSpacing.md,
        DsSpacing.page,
        DsSpacing.sm,
      ),
      child: Text(l.navHistory, style: text.headlineMedium),
    );

    if (data == null) {
      return SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [title],
        ),
      );
    }

    final vehicles = data.vehicles;
    final vehicleId = vehicles.any((v) => v.id == _vehicleId)
        ? _vehicleId
        : null;
    final all = [
      for (final e in data.entries)
        if (!_hidden.contains(e.id)) e,
    ];
    final shown = [
      for (final e in all)
        if (_filter.matches(e) &&
            (vehicleId == null || e.vehicleId == vehicleId))
          e,
    ];
    final names = {for (final v in vehicles) v.id: v.name};

    final Widget body;
    if (all.isEmpty) {
      body = vehicles.isEmpty
          ? EmptyState(
              drawing: Drawing.garage,
              title: l.vehiclesEmptyTitle,
              body: l.vehiclesEmptyBody,
              actionLabel: l.actionAddVehicle,
              onAction: () => openAddVehicle(context, ref),
            )
          : EmptyState(
              drawing: Drawing.receipt,
              title: l.historyEmptyTitle,
              body: l.historyEmptyBody,
              actionLabel: l.addFuelTitle,
              onAction: () => context.push(AppRoutes.addFuel),
            );
    } else if (shown.isEmpty) {
      body = EmptyState(
        drawing: Drawing.search,
        title: l.historyNoMatchTitle,
        body: l.historyNoMatchBody,
        actionLabel: l.actionClearFilters,
        onAction: () => setState(() {
          _filter = HistoryFilter.all;
          _vehicleId = null;
        }),
      );
    } else {
      body = _HistoryList(
        entries: shown,
        vehicleNames: vehicles.length > 1 && vehicleId == null ? names : null,
        onEdit: _edit,
        onDelete: _delete,
        adKey: _adKey,
      );
    }

    return SafeArea(
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          title,
          if (all.isNotEmpty) ...[
            _FilterBar(
              filter: _filter,
              onFilter: (value) => setState(() => _filter = value),
              vehicleLabel: vehicleId == null
                  ? l.allVehicles
                  : names[vehicleId]!,
              onVehicle: vehicles.length > 1
                  ? () => _pickVehicle(vehicles)
                  : null,
            ),
            const SizedBox(height: DsSpacing.xs),
          ],
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(
                bottom: shown.isEmpty ? DsSpacing.navClearance / 2 : 0,
              ),
              child: body,
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterBar extends StatelessWidget {
  const _FilterBar({
    required this.filter,
    required this.onFilter,
    required this.vehicleLabel,
    required this.onVehicle,
  });

  final HistoryFilter filter;
  final ValueChanged<HistoryFilter> onFilter;
  final String vehicleLabel;

  /// Null with one vehicle: there is nothing to choose.
  final VoidCallback? onVehicle;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return OverflowBox(
      maxWidth: MediaQuery.sizeOf(context).width,
      fit: OverflowBoxFit.deferToChild,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: DsSpacing.page),
        child: Row(
          children: [
            if (onVehicle != null) ...[
              ActionChip(
                avatar: const Icon(Icons.directions_car_rounded, size: 18),
                label: Text(vehicleLabel),
                onPressed: onVehicle,
              ),
              const SizedBox(width: DsSpacing.xs),
            ],
            for (final option in HistoryFilter.values) ...[
              if (option != HistoryFilter.values.first)
                const SizedBox(width: DsSpacing.xs),
              ChoiceChip(
                label: Text(option.label(l)),
                selected: option == filter,
                showCheckmark: false,
                onSelected: (_) => onFilter(option),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _HistoryList extends StatelessWidget {
  const _HistoryList({
    required this.entries,
    required this.vehicleNames,
    required this.onEdit,
    required this.onDelete,
    required this.adKey,
  });

  static const _rowsBeforeAd = 6;

  final GlobalKey adKey;
  final List<LogEntry> entries;

  /// Shown on each row when the list mixes vehicles.
  final Map<String, String>? vehicleNames;
  final ValueChanged<LogEntry> onEdit;
  final ValueChanged<LogEntry> onDelete;

  @override
  Widget build(BuildContext context) {
    // Month headers between rows: a header before the first row of a month.
    // The ad comes between two months, away from the rows that swipe.
    final items = <Object>[];
    var hasAd = false;
    DateTime? month;
    for (final entry in entries) {
      final local = entry.at.toLocal();
      final thisMonth = DateTime(local.year, local.month);
      if (thisMonth != month) {
        if (!hasAd && items.length > _rowsBeforeAd) {
          items.add(AdPlace.history);
          hasAd = true;
        }
        items.add(thisMonth);
        month = thisMonth;
      }
      items.add(entry);
    }
    if (!hasAd) items.add(AdPlace.history);

    return ListView.builder(
      padding: const EdgeInsets.only(bottom: DsSpacing.navClearance),
      itemCount: items.length,
      itemBuilder: (context, i) => switch (items[i]) {
        final DateTime month => _MonthHeader(month: month),
        final LogEntry entry => _SwipeRow(
          key: ValueKey(entry.id),
          onEdit: () => onEdit(entry),
          onDelete: () => onDelete(entry),
          child: HistoryRow(
            entry: entry,
            vehicleName: vehicleNames?[entry.vehicleId],
            onTap: () => onEdit(entry),
          ),
        ),
        // The key keeps the ad when the list around it changes.
        _ => AdBanner(key: adKey, place: AdPlace.history),
      },
    );
  }
}

class _MonthHeader extends ConsumerWidget {
  const _MonthHeader({required this.month});

  final DateTime month;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final f = ref.watch(formattersProvider);
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        DsSpacing.page,
        DsSpacing.md,
        DsSpacing.page,
        DsSpacing.xs,
      ),
      child: Text(
        f.monthYear(month),
        style: Theme.of(context).textTheme.titleSmall
            ?.copyWith(color: context.ds.textSecondary),
      ),
    );
  }
}

/// Swipe towards the end of the line to edit, towards the start to delete.
/// "Start" and "end" follow the reading direction, so Urdu and Arabic are
/// mirrored.
class _SwipeRow extends StatelessWidget {
  const _SwipeRow({
    super.key,
    required this.child,
    required this.onEdit,
    required this.onDelete,
  });

  final Widget child;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final colors = context.ds;
    final scheme = Theme.of(context).colorScheme;

    Widget background({
      required Color color,
      required Color foreground,
      required IconData icon,
      required String label,
      required AlignmentDirectional alignment,
    }) {
      return Container(
        color: color,
        alignment: alignment,
        padding: const EdgeInsets.symmetric(horizontal: DsSpacing.lg),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: foreground),
            const SizedBox(width: DsSpacing.xs),
            Text(
              label,
              style: Theme.of(context).textTheme.labelLarge
                  ?.copyWith(color: foreground),
            ),
          ],
        ),
      );
    }

    return Dismissible(
      key: key!,
      background: background(
        color: colors.brand,
        foreground: colors.onBrand,
        icon: Icons.edit_rounded,
        label: l.actionEdit,
        alignment: AlignmentDirectional.centerStart,
      ),
      secondaryBackground: background(
        color: scheme.error,
        foreground: scheme.onError,
        icon: Icons.delete_outline_rounded,
        label: l.actionDelete,
        alignment: AlignmentDirectional.centerEnd,
      ),
      confirmDismiss: (direction) async {
        if (direction == DismissDirection.startToEnd) {
          onEdit();
          return false;
        }
        return true;
      },
      onDismissed: (_) => onDelete(),
      child: child,
    );
  }
}

/// One log in History: what it was, when, and what it cost.
class HistoryRow extends ConsumerWidget {
  const HistoryRow({
    super.key,
    required this.entry,
    this.vehicleName,
    this.onTap,
    this.padding = const EdgeInsets.symmetric(
      horizontal: DsSpacing.page,
      vertical: DsSpacing.sm,
    ),
    this.background,
  });

  final LogEntry entry;
  final String? vehicleName;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;

  /// Defaults to the page background, so swiped rows cover what is under
  /// them.
  final Color? background;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final f = ref.watch(formattersProvider);
    final naming = ref.watch(countryProfileProvider).expenseNaming;
    final colors = context.ds;
    final text = Theme.of(context).textTheme;
    final distanceUnit = l.distanceShort(f.distanceUnit);

    String money(int minor, String? code) =>
        f.withCurrency(CurrencyInfo.of(code ?? f.currency.code)).money(minor);

    final (
      IconData icon,
      String title,
      List<String> details,
      String? trailing,
    ) = switch (entry) {
      FuelEntryRow(:final log, :final mileage) => (
        Icons.local_gas_station_rounded,
        '${l.fuel(log.fuelType)} · '
            '${f.number(log.quantityMilli / 1000, decimals: 1)} '
            '${l.energyUnit(log.fuelType.unit)}',
        [
          if (mileage != null)
            f.efficiencyFor(mileage.kmPerUnit, mileage.unit)
          else if (!log.isFullTank)
            l.partialFill,
        ],
        money(log.totalMinor, log.currency),
      ),
      ExpenseEntryRow(:final expense) => (
        expense.category == ExpenseCategory.service
            ? Icons.build_rounded
            : Icons.receipt_long_rounded,
        l.expenseCategory(expense.category, naming: naming),
        [?expense.note],
        money(expense.amountMinor, expense.currency),
      ),
      ServiceEntryRow(:final service) => (
        Icons.build_rounded,
        l.serviceKind(service.kind),
        [?service.note],
        service.costMinor == null
            ? null
            : money(service.costMinor!, service.currency),
      ),
      OdometerEntryRow(:final reading) => (
        Icons.speed_rounded,
        l.quickOdometer,
        [if (reading.meterReset) l.meterReplacedTag, ?reading.note],
        f.distance(reading.odometerM, unitLabel: distanceUnit),
      ),
    };
    final subtitle = [
      f.dayMonth(entry.at.toLocal()),
      ?vehicleName,
      ...details,
    ].join(' · ');

    return Material(
      color: background ?? colors.background,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: padding,
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: colors.brand.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 20, color: colors.brand),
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
                      style: text.titleSmall,
                    ),
                    Text(
                      subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: text.bodySmall?.copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              if (trailing != null) ...[
                const SizedBox(width: DsSpacing.sm),
                Text(
                  trailing,
                  style: text.titleSmall?.copyWith(
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
