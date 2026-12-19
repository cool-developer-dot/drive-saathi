import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/gen/app_localizations.dart';
import '../theme/ds_colors.dart';
import '../theme/tokens.dart';
import 'glass_surface.dart';

/// One-tap action: an icon in a soft circle with a label underneath.
class ActionTile extends StatelessWidget {
  const ActionTile({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.ds;
    return InkWell(
      borderRadius: BorderRadius.circular(DsRadii.field),
      onTap: () {
        HapticFeedback.lightImpact();
        onTap();
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: DsSpacing.xs),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: colors.brand.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: colors.brand),
            ),
            const SizedBox(height: DsSpacing.xs),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelMedium,
            ),
          ],
        ),
      ),
    );
  }
}

class QuickLogActions {
  const QuickLogActions({
    required this.onFuel,
    required this.onExpense,
    required this.onService,
    required this.onOdometer,
  });

  final VoidCallback onFuel;
  final VoidCallback onExpense;
  final VoidCallback onService;
  final VoidCallback onOdometer;
}

/// The four quick actions, in the order used everywhere.
class QuickLogRow extends StatelessWidget {
  const QuickLogRow({super.key, required this.actions});

  final QuickLogActions actions;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Row(
      children: [
        Expanded(
          child: ActionTile(
            icon: Icons.local_gas_station_rounded,
            label: l.quickFuel,
            onTap: actions.onFuel,
          ),
        ),
        Expanded(
          child: ActionTile(
            icon: Icons.receipt_long_rounded,
            label: l.quickExpense,
            onTap: actions.onExpense,
          ),
        ),
        Expanded(
          child: ActionTile(
            icon: Icons.build_rounded,
            label: l.quickService,
            onTap: actions.onService,
          ),
        ),
        Expanded(
          child: ActionTile(
            icon: Icons.speed_rounded,
            label: l.quickOdometer,
            onTap: actions.onOdometer,
          ),
        ),
      ],
    );
  }
}

/// Glass sheet that slides up from the + button.
Future<void> showQuickLogSheet(BuildContext context, QuickLogActions actions) {
  void closeThen(BuildContext sheetContext, VoidCallback action) {
    Navigator.of(sheetContext).pop();
    action();
  }

  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: false,
    builder: (sheetContext) {
      final l = AppLocalizations.of(sheetContext);
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(DsSpacing.sm),
          child: GlassSurface(
            borderRadius: BorderRadius.circular(DsRadii.sheet),
            padding: const EdgeInsets.fromLTRB(
              DsSpacing.md,
              DsSpacing.md,
              DsSpacing.md,
              DsSpacing.lg,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: sheetContext.ds.textSecondary.withValues(alpha: 0.4),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: DsSpacing.md),
                Text(
                  l.quickLogTitle,
                  style: Theme.of(sheetContext).textTheme.titleMedium,
                ),
                const SizedBox(height: DsSpacing.md),
                QuickLogRow(
                  actions: QuickLogActions(
                    onFuel: () => closeThen(sheetContext, actions.onFuel),
                    onExpense: () => closeThen(sheetContext, actions.onExpense),
                    onService: () => closeThen(sheetContext, actions.onService),
                    onOdometer: () =>
                        closeThen(sheetContext, actions.onOdometer),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}
