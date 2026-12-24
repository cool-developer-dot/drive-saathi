import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/enums.dart';
import '../theme/ds_colors.dart';
import '../theme/tokens.dart';
import 'glass_surface.dart';

IconData vehicleIcon(VehicleType type) => switch (type) {
  VehicleType.car => Icons.directions_car_rounded,
  VehicleType.bike => Icons.two_wheeler_rounded,
  VehicleType.ev => Icons.electric_car_rounded,
};

/// Glass pill at the top of the dashboard: vehicle, name and plate.
class VehicleSwitcherPill extends StatelessWidget {
  const VehicleSwitcherPill({
    super.key,
    required this.name,
    required this.type,
    this.plate,
    this.onTap,
    this.onSwipe,
  });

  final String name;
  final VehicleType type;
  final String? plate;
  final VoidCallback? onTap;

  /// 1 for the next vehicle, -1 for the one before. Swiping towards the
  /// start of the line brings the next one, as with pages.
  final ValueChanged<int>? onSwipe;

  /// Slower than this is a finger resting or slipping.
  static const _minSpeed = 200.0;

  void _swiped(BuildContext context, DragEndDetails details) {
    final speed = details.primaryVelocity ?? 0;
    if (speed.abs() < _minSpeed) return;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    HapticFeedback.selectionClick();
    onSwipe!((speed < 0) == rtl ? -1 : 1);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.ds;
    final text = Theme.of(context).textTheme;
    // One button of its own: without this, screen readers and voice control
    // take the whole top row for it, with Settings in the middle.
    return MergeSemantics(
      child: GlassSurface(
        child: GestureDetector(
          onHorizontalDragEnd: onSwipe == null
              ? null
              : (details) => _swiped(context, details),
          child: InkWell(
            customBorder: const StadiumBorder(),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(6, 6, 14, 6),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: colors.brand.withValues(alpha: 0.16),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      vehicleIcon(type),
                      size: 20,
                      color: colors.brand,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Flexible(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: text.titleSmall?.copyWith(height: 1.2),
                        ),
                        if (plate != null && plate!.isNotEmpty)
                          Text(
                            plate!,
                            maxLines: 1,
                            style: text.labelSmall?.copyWith(
                              color: colors.textSecondary,
                              height: 1.2,
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: DsSpacing.xs),
                  Icon(
                    Icons.unfold_more_rounded,
                    size: 18,
                    color: colors.textSecondary,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
