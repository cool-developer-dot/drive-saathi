import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

enum PillButtonVariant { filled, tonal, outlined }

/// Pill-shaped button with a light haptic tap.
class PillButton extends StatelessWidget {
  const PillButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.variant = PillButtonVariant.filled,
    this.expand = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final PillButtonVariant variant;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final tap = onPressed == null
        ? null
        : () {
            HapticFeedback.lightImpact();
            onPressed!();
          };
    final labelWidget = Text(
      label,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
    final iconWidget = icon == null ? null : Icon(icon, size: 20);

    final Widget button = switch (variant) {
      PillButtonVariant.filled =>
        iconWidget == null
            ? FilledButton(onPressed: tap, child: labelWidget)
            : FilledButton.icon(
                onPressed: tap,
                icon: iconWidget,
                label: labelWidget,
              ),
      PillButtonVariant.tonal =>
        iconWidget == null
            ? FilledButton.tonal(onPressed: tap, child: labelWidget)
            : FilledButton.tonalIcon(
                onPressed: tap,
                icon: iconWidget,
                label: labelWidget,
              ),
      PillButtonVariant.outlined =>
        iconWidget == null
            ? OutlinedButton(onPressed: tap, child: labelWidget)
            : OutlinedButton.icon(
                onPressed: tap,
                icon: iconWidget,
                label: labelWidget,
              ),
    };

    return expand ? SizedBox(width: double.infinity, child: button) : button;
  }
}
