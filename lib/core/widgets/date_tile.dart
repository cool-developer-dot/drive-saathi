import 'package:material_ui/material_ui.dart';

import '../theme/ds_colors.dart';
import '../theme/tokens.dart';

/// A tappable date in the same style as a keypad field.
class DateTile extends StatelessWidget {
  const DateTile({
    super.key,
    required this.label,
    required this.value,
    required this.onTap,
  });

  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.ds;
    final text = Theme.of(context).textTheme;
    return Material(
      color: colors.surfaceSolid,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(DsRadii.card - 4),
        side: BorderSide(color: colors.outline),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: DsSpacing.md,
            vertical: DsSpacing.sm,
          ),
          child: Row(
            children: [
              Icon(
                Icons.calendar_today_rounded,
                size: 20,
                color: colors.textSecondary,
              ),
              const SizedBox(width: DsSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: text.labelMedium?.copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                    Text(value, style: text.titleMedium),
                  ],
                ),
              ),
              Icon(Icons.expand_more_rounded, color: colors.textSecondary),
            ],
          ),
        ),
      ),
    );
  }
}

/// [day]'s date with [time]'s time of day, so entries on one day keep the
/// order they were logged in.
DateTime onDay(DateTime day, DateTime time) => DateTime(
  day.year,
  day.month,
  day.day,
  time.hour,
  time.minute,
  time.second,
  time.millisecond,
);

/// Opens the date picker for a log: any day up to today.
Future<DateTime?> pickLogDate(
  BuildContext context, {
  required DateTime current,
  required DateTime now,
}) async {
  final picked = await showDatePicker(
    context: context,
    initialDate: current.isAfter(now) ? now : current,
    firstDate: DateTime(2000),
    lastDate: now,
    currentDate: now,
  );
  if (picked == null) return null;
  final sameDay =
      picked.year == current.year &&
      picked.month == current.month &&
      picked.day == current.day;
  return sameDay ? current : onDay(picked, current);
}
