import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../app/routes.dart';
import '../../core/l10n/labels.dart';
import '../../core/widgets/undo_snack_bar.dart';
import '../../data/db/app_database.dart';
import '../ads/vehicle_limit.dart';

/// Opens Add vehicle. Past the free limit the driver first watches an ad or
/// gets Pro.
Future<void> openAddVehicle(BuildContext context, WidgetRef ref) async {
  final limit = ref.read(vehicleLimitProvider);
  if (limit != null) {
    final count = (await ref.read(vehiclesProvider.future)).length;
    if (!context.mounted) return;
    if (count >= limit &&
        !await askForAnotherVehicle(context, ref, vehicles: count)) {
      return;
    }
  }
  if (context.mounted) await context.push(AppRoutes.addVehicle);
}

/// Makes [vehicle] the one the dashboard and quick log use, and remembers it.
Future<void> useVehicle(WidgetRef ref, Vehicle vehicle) => ref
    .read(preferencesProvider.notifier)
    .change((p) => p.copyWith(activeVehicleId: vehicle.id));

/// Asks first, then deletes [vehicle] and its logs, with Undo. Returns
/// whether it was deleted.
Future<bool> deleteVehicleWithUndo(
  BuildContext context,
  WidgetRef ref,
  Vehicle vehicle,
) async {
  final l = context.l10n;
  final messenger = ScaffoldMessenger.of(context);
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(l.deleteVehicleTitle(vehicle.name)),
      content: Text(l.deleteVehicleBody),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: Text(l.actionCancel),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: Theme.of(dialogContext).colorScheme.error,
            foregroundColor: Theme.of(dialogContext).colorScheme.onError,
          ),
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: Text(l.actionDelete),
        ),
      ],
    ),
  );
  if (confirmed != true) return false;
  final repository = ref.read(vehicleRepositoryProvider);
  final deletion = await repository.delete(vehicle.id);
  showUndoSnackBar(
    messenger,
    message: l.vehicleDeleted,
    undoLabel: l.actionUndo,
    onUndo: () => repository.restore(deletion),
  );
  return true;
}
