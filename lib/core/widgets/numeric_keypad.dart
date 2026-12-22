import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/units.dart';
import '../l10n/labels.dart';
import '../theme/ds_colors.dart';
import '../theme/tokens.dart';
import '../theme/typography.dart';

/// Keys a [NumericKeypad] sends: '0'–'9', '.', or [NumericKeypad.backspace].
typedef KeypadCallback = void Function(String key);

/// Large number pad for fast entry on Add fuel. The layout stays 1-2-3 left to
/// right in every language, like a phone dialler.
class NumericKeypad extends StatelessWidget {
  const NumericKeypad({
    super.key,
    required this.onKey,
    this.onClear,
    this.digitStyle = DigitStyle.western,
    this.allowDecimal = true,
    this.keyHeight = 56,
  });

  static const backspace = 'backspace';

  final KeypadCallback onKey;

  /// Called on a long press of backspace.
  final VoidCallback? onClear;
  final DigitStyle digitStyle;
  final bool allowDecimal;
  final double keyHeight;

  static const _rows = [
    ['1', '2', '3'],
    ['4', '5', '6'],
    ['7', '8', '9'],
    ['.', '0', backspace],
  ];

  static const _arabicIndic = [
    '٠',
    '١',
    '٢',
    '٣',
    '٤',
    '٥',
    '٦',
    '٧',
    '٨',
    '٩',
  ];

  String _label(String key) {
    if (key == '.') return digitStyle == DigitStyle.arabicIndic ? '٫' : '.';
    final digit = int.tryParse(key);
    if (digit == null || digitStyle == DigitStyle.western) return key;
    return _arabicIndic[digit];
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final row in _rows)
            Row(
              children: [
                for (final key in row)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(DsSpacing.xxs),
                      child: _KeypadKey(
                        height: keyHeight,
                        enabled: key != '.' || allowDecimal,
                        onTap: () {
                          HapticFeedback.selectionClick();
                          onKey(key);
                        },
                        onLongPress: key == backspace ? onClear : null,
                        child: key == backspace
                            ? Icon(
                                Icons.backspace_outlined,
                                size: 22,
                                semanticLabel: context.l10n.keypadDelete,
                              )
                            : Text(
                                _label(key),
                                style: figureStyle(
                                  Theme.of(context).textTheme.headlineSmall!,
                                  weight: FontWeight.w500,
                                ),
                              ),
                      ),
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

class _KeypadKey extends StatelessWidget {
  const _KeypadKey({
    required this.child,
    required this.onTap,
    required this.height,
    required this.enabled,
    this.onLongPress,
  });

  final Widget child;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;
  final double height;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final colors = context.ds;
    return Material(
      color: enabled ? colors.surfaceSolid : Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(DsRadii.field),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: enabled ? onTap : null,
        onLongPress: enabled ? onLongPress : null,
        child: SizedBox(
          height: height,
          child: Center(
            child: IconTheme.merge(
              data: IconThemeData(color: colors.textPrimary),
              child: DefaultTextStyle.merge(
                style: TextStyle(color: colors.textPrimary),
                child: Opacity(opacity: enabled ? 1 : 0, child: child),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
