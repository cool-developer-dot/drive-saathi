import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../app/routes.dart';
import '../../core/l10n/labels.dart';
import '../../core/theme/ds_colors.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/ds_card.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/illustration.dart';
import '../../core/widgets/pill_button.dart';
import '../../core/widgets/stat_chip.dart';
import '../../data/db/app_database.dart';
import '../../domain/remote_values.dart';
import '../ads/ad_banner.dart';
import 'vehicle_actions.dart';

/// Every vehicle, one card each. Tap to edit; the menu switches or deletes.
class VehiclesScreen extends ConsumerWidget {
  const VehiclesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final vehicles = ref.watch(vehiclesProvider);
    final active = switch (ref.watch(activeVehicleProvider)) {
      AsyncData(:final value) => value,
      _ => null,
    };

    return Scaffold(
      appBar: AppBar(title: Text(l.navVehicles)),
      body: SafeArea(
        top: false,
        child: switch (vehicles) {
          AsyncData(:final value) when value.isEmpty => EmptyState(
            drawing: Drawing.garage,
            title: l.vehiclesEmptyTitle,
            body: l.vehiclesEmptyBody,
            actionLabel: l.actionAddVehicle,
            onAction: () => openAddVehicle(context, ref),
          ),
          AsyncData(:final value) => Column(
            children: [
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(
                    0,
                    DsSpacing.xs,
                    0,
                    DsSpacing.md,
                  ),
                  itemCount: value.length + 1,
                  separatorBuilder: (_, i) => SizedBox(
                    height: i == value.length - 1 ? 0 : DsSpacing.sm,
                  ),
                  itemBuilder: (context, i) => i == value.length
                      ? const AdBanner(place: AdPlace.vehicles)
                      : Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: DsSpacing.page,
                          ),
                          child: VehicleCard(
                            vehicle: value[i],
                            inUse: value[i].id == active?.id,
                          ),
                        ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  DsSpacing.page,
                  0,
                  DsSpacing.page,
                  DsSpacing.md,
                ),
                child: PillButton(
                  label: l.actionAddVehicle,
                  icon: Icons.add_rounded,
                  expand: true,
                  onPressed: () => openAddVehicle(context, ref),
                ),
              ),
            ],
          ),
          _ => const SizedBox.shrink(),
        },
      ),
    );
  }
}

enum _CardAction { use, edit, delete }

class VehicleCard extends ConsumerWidget {
  const VehicleCard({super.key, required this.vehicle, required this.inUse});

  final Vehicle vehicle;
  final bool inUse;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final f = ref.watch(formattersProvider);
    final colors = context.ds;
    final text = Theme.of(context).textTheme;
    final odometer = f.distance(
      vehicle.odometerM,
      unitLabel: l.distanceShort(f.distanceUnit),
    );
    final plate = vehicle.plate;
    final numbers = ref.watch(numbersProvider).value;
    final cost = numbers?.totals(vehicleId: vehicle.id).totalMinor ?? 0;
    final mileage = numbers?.efficiency(vehicleId: vehicle.id);

    void edit() =>
        context.push(AppRoutes.edit(AppRoutes.editVehicle, vehicle.id));

    return DsCard(
      padding: const EdgeInsetsDirectional.fromSTEB(
        DsSpacing.md,
        DsSpacing.sm,
        DsSpacing.xxs,
        DsSpacing.sm,
      ),
      onTap: edit,
      child: Column(
        children: [
          Row(
            children: [
              Illustration(vehicleDrawing(vehicle.type), width: 72),
              const SizedBox(width: DsSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // The badge moves under a long name.
                    Wrap(
                      spacing: DsSpacing.xs,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          vehicle.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: text.titleMedium,
                        ),
                        if (inUse) _InUseBadge(label: l.vehicleInUse),
                      ],
                    ),
                    if (plate != null)
                      Text(
                        plate,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: text.bodyMedium?.copyWith(
                          color: colors.textSecondary,
                        ),
                      ),
                    Text(
                      odometer,
                      maxLines: 1,
                      style: text.bodyMedium?.copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              PopupMenuButton<_CardAction>(
                icon: const Icon(Icons.more_vert_rounded),
                onSelected: (action) => switch (action) {
                  _CardAction.use => useVehicle(ref, vehicle),
                  _CardAction.edit => edit(),
                  _CardAction.delete => deleteVehicleWithUndo(
                    context,
                    ref,
                    vehicle,
                  ),
                },
                itemBuilder: (context) => [
                  if (!inUse)
                    PopupMenuItem(
                      value: _CardAction.use,
                      child: Text(l.actionUseVehicle),
                    ),
                  PopupMenuItem(
                    value: _CardAction.edit,
                    child: Text(l.actionEdit),
                  ),
                  PopupMenuItem(
                    value: _CardAction.delete,
                    child: Text(l.actionDelete),
                  ),
                ],
              ),
            ],
          ),
          // Everything ever logged for this vehicle, not only this month.
          if (cost > 0 || mileage != null)
            Padding(
              padding: const EdgeInsetsDirectional.only(
                top: DsSpacing.sm,
                end: DsSpacing.sm,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: StatChip(
                      icon: Icons.payments_rounded,
                      label: l.statTotalCost,
                      value: cost > 0 ? f.money(cost) : l.valueUnknown,
                    ),
                  ),
                  const SizedBox(width: DsSpacing.sm),
                  Expanded(
                    child: StatChip(
                      icon: Icons.local_gas_station_rounded,
                      label: l.statAverageMileage,
                      value: mileage == null
                          ? l.valueUnknown
                          : f.efficiencyFor(mileage.kmPerUnit, mileage.unit),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _InUseBadge extends StatelessWidget {
  const _InUseBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = context.ds;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: DsSpacing.xs,
        vertical: 2,
      ),
      decoration: BoxDecoration(
        color: colors.brand.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(DsRadii.pill),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: Theme.of(context).textTheme.labelSmall
            ?.copyWith(color: colors.brand),
      ),
    );
  }
}
