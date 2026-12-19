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
  });

  final String name;
  final VehicleType type;
  final String? plate;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.ds;
    final text = Theme.of(context).textTheme;
    return GlassSurface(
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
                child: Icon(vehicleIcon(type), size: 20, color: colors.brand),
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
    );
  }
}
