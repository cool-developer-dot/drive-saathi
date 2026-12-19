import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../app/routes.dart';
import '../../core/l10n/labels.dart';
import '../../core/theme/ds_colors.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/vehicle_switcher_pill.dart';
import '../../data/db/app_database.dart';
import 'vehicle_actions.dart';

/// The dashboard's vehicle pill opens this: pick the vehicle to show and
/// log for, or go to Manage vehicles. The choice is remembered.
Future<void> showVehicleSwitcher(BuildContext context, WidgetRef ref) {
  return showModalBottomSheet<void>(
    context: context,
    // Above the bottom bar, which belongs to the shell under this route.
    useRootNavigator: true,
    isScrollControlled: true,
    builder: (sheetContext) => const _VehicleSwitcherSheet(),
  ).then((_) {});
}

class _VehicleSwitcherSheet extends ConsumerWidget {
  const _VehicleSwitcherSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final colors = context.ds;
    final text = Theme.of(context).textTheme;
    final vehicles = switch (ref.watch(vehiclesProvider)) {
      AsyncData(:final value) => value,
      _ => const <Vehicle>[],
    };
    final activeId = switch (ref.watch(activeVehicleProvider)) {
      AsyncData(:final value) => value?.id,
      _ => null,
    };

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(DsSpacing.sm),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * 0.7,
          ),
          child: Material(
            color: colors.surfaceSolid,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(DsRadii.sheet),
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    DsSpacing.lg,
                    DsSpacing.lg,
                    DsSpacing.lg,
                    DsSpacing.xs,
                  ),
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(l.switchVehicleTitle, style: text.titleMedium),
                  ),
                ),
                Flexible(
                  child: ListView(
                    shrinkWrap: true,
                    children: [
                      for (final vehicle in vehicles)
                        ListTile(
                          leading: Icon(
                            vehicleIcon(vehicle.type),
                            color: colors.brand,
                          ),
                          title: Text(
                            vehicle.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          subtitle: vehicle.plate == null
                              ? null
                              : Text(vehicle.plate!),
                          trailing: vehicle.id == activeId
                              ? Icon(Icons.check_rounded, color: colors.brand)
                              : null,
                          onTap: () async {
                            await useVehicle(ref, vehicle);
                            if (context.mounted) Navigator.of(context).pop();
                          },
                        ),
                    ],
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.tune_rounded),
                  title: Text(l.actionManageVehicles),
                  onTap: () {
                    Navigator.of(context).pop();
                    context.push(AppRoutes.vehicles);
                  },
                ),
                const SizedBox(height: DsSpacing.xs),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
