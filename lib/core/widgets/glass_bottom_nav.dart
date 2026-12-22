import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/ds_colors.dart';
import '../theme/tokens.dart';
import 'glass_surface.dart';

class GlassNavItem {
  const GlassNavItem({
    required this.icon,
    required this.selectedIcon,
    required this.label,
  });

  final IconData icon;
  final IconData selectedIcon;
  final String label;
}

/// Floating frosted navigation bar with a centre + button for quick logging.
/// Expects exactly four items: two either side of the + button.
class GlassBottomNav extends StatelessWidget {
  const GlassBottomNav({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.onSelect,
    required this.onCenterPressed,
    required this.centerLabel,
  }) : assert(items.length == 4);

  final List<GlassNavItem> items;
  final int currentIndex;
  final ValueChanged<int> onSelect;
  final VoidCallback onCenterPressed;
  final String centerLabel;

  @override
  Widget build(BuildContext context) {
    Widget item(int index) => Expanded(
      child: _NavButton(
        item: items[index],
        selected: index == currentIndex,
        onTap: () => onSelect(index),
      ),
    );

    return SafeArea(
      top: false,
      minimum: const EdgeInsets.only(bottom: DsSpacing.sm),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: DsSpacing.md),
        child: GlassSurface(
          borderRadius: BorderRadius.circular(32),
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
          child: Row(
            children: [
              item(0),
              item(1),
              _CenterButton(onPressed: onCenterPressed, label: centerLabel),
              item(2),
              item(3),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavButton extends StatelessWidget {
  const _NavButton({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final GlassNavItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.ds;
    final tone = selected ? colors.brand : colors.textSecondary;
    return Semantics(
      selected: selected,
      button: true,
      label: item.label,
      // The child's own tap is left out with the rest of its semantics.
      onTap: onTap,
      excludeSemantics: true,
      child: InkResponse(
        onTap: () {
          HapticFeedback.selectionClick();
          onTap();
        },
        radius: 32,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedContainer(
                duration: DsMotion.of(context, DsMotion.normal),
                curve: DsMotion.standard,
                width: 52,
                height: 30,
                decoration: BoxDecoration(
                  color: selected
                      ? colors.brand.withValues(alpha: 0.16)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(DsRadii.pill),
                ),
                child: Icon(
                  selected ? item.selectedIcon : item.icon,
                  size: 22,
                  color: tone,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                item.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelSmall
                    ?.copyWith(color: tone, height: 1.3),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CenterButton extends StatelessWidget {
  const _CenterButton({required this.onPressed, required this.label});

  final VoidCallback onPressed;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = context.ds;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Tooltip(
        message: label,
        child: Material(
          color: colors.brand,
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: () {
              HapticFeedback.mediumImpact();
              onPressed();
            },
            child: SizedBox.square(
              dimension: 54,
              child: Icon(Icons.add_rounded, size: 30, color: colors.onBrand),
            ),
          ),
        ),
      ),
    );
  }
}
