import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/enums.dart';
import '../l10n/labels.dart';
import '../theme/ds_colors.dart';
import '../theme/tokens.dart';
import 'vehicle_switcher_pill.dart';

/// The vehicle form used in onboarding and on the Vehicles screen: type,
/// name, plate, odometer and fuel.
class VehicleFields extends StatelessWidget {
  const VehicleFields({
    super.key,
    required this.type,
    required this.onType,
    required this.fuels,
    required this.fuel,
    required this.onFuel,
    required this.name,
    required this.plate,
    required this.distanceLabel,
    this.odometer,
    this.odometerLabel,
    this.odometerHint,
  });

  final VehicleType type;
  final ValueChanged<VehicleType> onType;

  /// Fuels sold in the driver's country for [type].
  final List<FuelType> fuels;
  final FuelType fuel;
  final ValueChanged<FuelType> onFuel;
  final TextEditingController name;
  final TextEditingController plate;

  /// The odometer the vehicle starts with. Null hides it.
  final TextEditingController? odometer;

  /// Defaults to "Odometer reading" and "What the meter shows now".
  final String? odometerLabel;
  final String? odometerHint;
  final String distanceLabel;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            for (final option in VehicleType.values) ...[
              Expanded(
                child: VehicleTypeCard(
                  type: option,
                  label: l.vehicleType(option),
                  selected: option == type,
                  onTap: () => onType(option),
                ),
              ),
              if (option != VehicleType.values.last)
                const SizedBox(width: DsSpacing.sm),
            ],
          ],
        ),
        const SizedBox(height: DsSpacing.lg),
        TextField(
          controller: name,
          textInputAction: TextInputAction.next,
          textCapitalization: TextCapitalization.words,
          maxLength: 60,
          decoration: InputDecoration(
            labelText: l.fieldVehicleName,
            hintText: l.fieldVehicleNameHint,
            counterText: '',
          ),
        ),
        const SizedBox(height: DsSpacing.sm),
        TextField(
          controller: plate,
          textInputAction: odometer == null
              ? TextInputAction.done
              : TextInputAction.next,
          textCapitalization: TextCapitalization.characters,
          decoration: InputDecoration(labelText: l.fieldPlate),
        ),
        if (odometer != null) ...[
          const SizedBox(height: DsSpacing.sm),
          TextField(
            controller: odometer,
            keyboardType: const TextInputType.numberWithOptions(decimal: false),
            inputFormatters: [LengthLimitingTextInputFormatter(9)],
            decoration: InputDecoration(
              labelText: odometerLabel ?? l.fieldOdometer,
              hintText: odometerHint ?? l.fieldOdometerHint,
              suffixText: distanceLabel,
            ),
          ),
        ],
        if (fuels.length > 1) ...[
          const SizedBox(height: DsSpacing.lg),
          FieldLabel(l.fieldFuelType),
          Wrap(
            spacing: DsSpacing.xs,
            runSpacing: DsSpacing.xs,
            children: [
              for (final option in fuels)
                ChoiceChip(
                  label: Text(l.fuel(option)),
                  selected: option == fuel,
                  onSelected: (_) => onFuel(option),
                ),
            ],
          ),
        ],
      ],
    );
  }
}

class VehicleTypeCard extends StatelessWidget {
  const VehicleTypeCard({
    super.key,
    required this.type,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final VehicleType type;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.ds;
    return Material(
      color: selected
          ? colors.brand.withValues(alpha: 0.12)
          : colors.surfaceSolid,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(DsRadii.card - 4),
        side: BorderSide(
          color: selected ? colors.brand : colors.outline,
          width: selected ? 2 : 1,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          HapticFeedback.selectionClick();
          onTap();
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: DsSpacing.md),
          child: Column(
            children: [
              Icon(
                vehicleIcon(type),
                size: 32,
                color: selected ? colors.brand : colors.textSecondary,
              ),
              const SizedBox(height: DsSpacing.xs),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelLarge,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A small grey label above a group of chips or buttons.
class FieldLabel extends StatelessWidget {
  const FieldLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: DsSpacing.xs),
      child: Text(
        text,
        style: Theme.of(context).textTheme.labelLarge
            ?.copyWith(color: context.ds.textSecondary),
      ),
    );
  }
}
