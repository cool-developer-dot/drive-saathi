import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../app/routes.dart';
import '../../core/l10n/labels.dart';
import '../../core/theme/ds_colors.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/illustration.dart';
import '../../core/widgets/pill_button.dart';
import '../../core/widgets/undo_snack_bar.dart';
import '../../data/ads/ads_platform.dart';
import '../../domain/enums.dart';
import '../../domain/remote_values.dart';

enum _Way { ad, pro }

/// Asks how to go past the free limit: a short ad for one more vehicle, or
/// Pro. True when another vehicle may be added now.
///
/// When there is no ad to watch, such as without internet, the vehicle is
/// free: the app must work fully offline.
Future<bool> askForAnotherVehicle(
  BuildContext context,
  WidgetRef ref, {
  required int vehicles,
}) async {
  final way = await showModalBottomSheet<_Way>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    builder: (_) => const _VehicleLimitSheet(),
  );
  if (way == null || !context.mounted) return false;
  switch (way) {
    case _Way.pro:
      await context.push(AppRoutes.pro);
      return ref.read(hasProProvider).value ?? false;
    case _Way.ad:
      return _watchAd(context, ref, vehicles: vehicles);
  }
}

Future<bool> _watchAd(
  BuildContext context,
  WidgetRef ref, {
  required int vehicles,
}) async {
  final l = context.l10n;
  final messenger = ScaffoldMessenger.of(context);
  final navigator = Navigator.of(context, rootNavigator: true);
  final waiting = DialogRoute<void>(
    context: context,
    barrierDismissible: false,
    builder: (_) => PopScope(
      canPop: false,
      child: AlertDialog(
        content: Row(
          children: [
            const CircularProgressIndicator(),
            const SizedBox(width: DsSpacing.lg),
            Expanded(child: Text(l.adLoading)),
          ],
        ),
      ),
    ),
  );
  navigator.push(waiting);
  final RewardResult result;
  try {
    result = await ref.read(adsProvider.notifier).showRewarded();
  } finally {
    if (waiting.isActive) navigator.removeRoute(waiting);
  }
  switch (result) {
    case RewardResult.earned:
      final free =
          ref.read(remoteValuesProvider).value?.freeVehicles ??
          RemoteValues.minFreeVehicles;
      await ref
          .read(unlockedVehiclesProvider.notifier)
          .unlockOneMore(vehicles: vehicles, free: free);
      return true;
    case RewardResult.closedEarly:
      showMessage(messenger, l.adClosedEarly);
      return false;
    case RewardResult.noAd:
      showMessage(messenger, l.adNotAvailable);
      return true;
  }
}

class _VehicleLimitSheet extends ConsumerWidget {
  const _VehicleLimitSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final f = ref.watch(formattersProvider);
    final text = Theme.of(context).textTheme;
    final free =
        ref.watch(remoteValuesProvider).value?.freeVehicles ??
        RemoteValues.minFreeVehicles;
    const gap = SizedBox(height: DsSpacing.sm);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(DsSpacing.sm),
        child: Material(
          color: context.ds.surfaceSolid,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(DsRadii.sheet),
          ),
          clipBehavior: Clip.antiAlias,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(DsSpacing.lg),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Illustration(
                    vehicleDrawing(VehicleType.car),
                    width: 120,
                  ),
                ),
                gap,
                Text(l.vehicleLimitTitle, style: text.titleLarge),
                const SizedBox(height: DsSpacing.xs),
                Text(
                  '${f.digits(l.vehicleLimitBody(free))} '
                  '${l.vehicleLimitOffer}',
                  style: text.bodyMedium?.copyWith(
                    color: context.ds.textSecondary,
                  ),
                ),
                const SizedBox(height: DsSpacing.lg),
                PillButton(
                  label: l.actionWatchAd,
                  icon: Icons.play_circle_outline_rounded,
                  onPressed: () => Navigator.of(context).pop(_Way.ad),
                  expand: true,
                ),
                gap,
                PillButton(
                  label: l.actionGetPro,
                  icon: Icons.workspace_premium_rounded,
                  variant: PillButtonVariant.tonal,
                  onPressed: () => Navigator.of(context).pop(_Way.pro),
                  expand: true,
                ),
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(l.actionNotNow),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
