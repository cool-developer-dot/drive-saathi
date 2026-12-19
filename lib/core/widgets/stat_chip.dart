import 'package:material_ui/material_ui.dart';

import '../theme/ds_colors.dart';
import '../theme/tokens.dart';
import '../theme/typography.dart';

/// A small label-and-number block, e.g. "Cost per km / Rs 14.2".
class StatChip extends StatelessWidget {
  const StatChip({
    super.key,
    required this.label,
    required this.value,
    this.icon,
  });

  final String label;
  final String value;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final colors = context.ds;
    final text = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: DsSpacing.sm + 2,
        vertical: DsSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: colors.surfaceMuted,
        borderRadius: BorderRadius.circular(DsRadii.chip + 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              if (icon != null) ...[
                Icon(icon, size: 16, color: colors.textSecondary),
                const SizedBox(width: DsSpacing.xxs),
              ],
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: text.labelMedium?.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: DsSpacing.xxs),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              value,
              maxLines: 1,
              // Never wrap: bidi marks can make the measured width a hair
              // short, which would push the last glyph onto a hidden line.
              softWrap: false,
              style: figureStyle(
                text.titleMedium!,
                weight: FontWeight.w600,
              ).copyWith(color: colors.textPrimary),
            ),
          ),
        ],
      ),
    );
  }
}

/// "+8% vs last month". For spending, a rise is shown in amber and a fall in
/// green.
class ChangeBadge extends StatelessWidget {
  const ChangeBadge({super.key, required this.label, required this.isIncrease});

  final String label;
  final bool isIncrease;

  @override
  Widget build(BuildContext context) {
    final colors = context.ds;
    final tone = isIncrease ? colors.dueSoon : colors.done;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: tone.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(DsRadii.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isIncrease
                ? Icons.trending_up_rounded
                : Icons.trending_down_rounded,
            size: 16,
            color: tone,
          ),
          const SizedBox(width: DsSpacing.xxs),
          Flexible(
            child: Text(
              label,
              style: Theme.of(context).textTheme.labelMedium
                  ?.copyWith(color: tone),
            ),
          ),
        ],
      ),
    );
  }
}

/// Marks screens that still show sample numbers.
class SampleBadge extends StatelessWidget {
  const SampleBadge({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = context.ds;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        border: Border.all(color: colors.outline),
        borderRadius: BorderRadius.circular(DsRadii.pill),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall
            ?.copyWith(color: colors.textSecondary),
      ),
    );
  }
}
