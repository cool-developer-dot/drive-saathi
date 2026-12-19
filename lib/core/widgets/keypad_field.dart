import 'package:material_ui/material_ui.dart';

import '../theme/ds_colors.dart';
import '../theme/tokens.dart';
import '../theme/typography.dart';

/// One tappable number field; the keypad types into whichever is focused.
class KeypadField extends StatelessWidget {
  const KeypadField({
    super.key,
    required this.label,
    required this.value,
    required this.focused,
    required this.onTap,
    this.prefix,
    this.suffix,
    this.large = false,
    this.calculatedLabel,
    this.placeholder = '0',
  });

  final String label;
  final String placeholder;
  final String value;
  final bool focused;
  final VoidCallback onTap;

  /// Currency symbol, always shown left of the number ("Rs 5,000").
  final String? prefix;

  /// Unit, shown after the number in reading order ("18.32 L").
  final String? suffix;
  final bool large;

  /// Shown beside the label when the value was worked out or estimated
  /// rather than typed, such as "Calculated" or "Estimated".
  final String? calculatedLabel;

  @override
  Widget build(BuildContext context) {
    final colors = context.ds;
    final text = Theme.of(context).textTheme;
    final valueStyle =
        figureStyle(
          large ? text.headlineLarge! : text.titleLarge!,
          weight: large ? FontWeight.w700 : FontWeight.w600,
        ).copyWith(
          color: value.isEmpty ? colors.textSecondary : colors.textPrimary,
        );

    final unitStyle = text.titleSmall?.copyWith(color: colors.textSecondary);

    return Semantics(
      textField: true,
      focused: focused,
      label: label,
      value: value,
      child: Material(
        color: colors.surfaceSolid,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(DsRadii.card - 4),
          side: BorderSide(
            color: focused ? colors.brand : colors.outline,
            width: focused ? 2 : 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: DsSpacing.md,
              vertical: large ? DsSpacing.md : DsSpacing.sm,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: text.labelMedium?.copyWith(
                          color: colors.textSecondary,
                        ),
                      ),
                    ),
                    if (calculatedLabel != null && value.isNotEmpty)
                      Text(
                        calculatedLabel!,
                        style: text.labelSmall?.copyWith(color: colors.brand),
                      ),
                  ],
                ),
                const SizedBox(height: DsSpacing.xxs),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    // Numbers read left to right in every language.
                    Flexible(
                      child: Directionality(
                        textDirection: TextDirection.ltr,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            if (prefix != null) ...[
                              Text(prefix!, style: unitStyle),
                              const SizedBox(width: DsSpacing.xxs + 2),
                            ],
                            Flexible(
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  value.isEmpty ? placeholder : value,
                                  style: valueStyle,
                                  softWrap: false,
                                ),
                              ),
                            ),
                            if (focused)
                              _Caret(
                                height: large ? 30 : 22,
                                color: colors.brand,
                              ),
                          ],
                        ),
                      ),
                    ),
                    if (suffix != null) ...[
                      const SizedBox(width: DsSpacing.xxs + 2),
                      Text(suffix!, style: unitStyle),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Caret extends StatefulWidget {
  const _Caret({required this.height, required this.color});

  final double height;
  final Color color;

  @override
  State<_Caret> createState() => _CaretState();
}

class _CaretState extends State<_Caret> with SingleTickerProviderStateMixin {
  late final AnimationController _blink = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1000),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _blink.stop();
      _blink.value = 1;
    } else if (!_blink.isAnimating) {
      _blink.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _blink.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _blink,
      child: Container(
        margin: const EdgeInsetsDirectional.only(start: 2),
        width: 2,
        height: widget.height,
        color: widget.color,
      ),
    );
  }
}
