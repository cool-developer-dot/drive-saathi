import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/format/app_formatters.dart';
import '../../core/l10n/labels.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/pill_button.dart';
import '../../core/widgets/undo_snack_bar.dart';
import '../../core/widgets/vehicle_fields.dart';
import '../../data/db/app_database.dart';
import '../../data/repositories/vehicle_repository.dart';
import '../../domain/enums.dart';
import '../../domain/units.dart';
import 'vehicle_actions.dart';

/// Add a vehicle, or edit one with [editId]. The same fields as the last
/// onboarding step.
class VehicleFormScreen extends ConsumerStatefulWidget {
  const VehicleFormScreen({super.key, this.editId});

  final String? editId;

  @override
  ConsumerState<VehicleFormScreen> createState() => _VehicleFormScreenState();
}

class _VehicleFormScreenState extends ConsumerState<VehicleFormScreen> {
  final _name = TextEditingController();
  final _plate = TextEditingController();
  final _odometer = TextEditingController();
  VehicleType _type = VehicleType.car;
  FuelType? _fuel;
  Vehicle? _editing;
  bool _saving = false;

  /// The starting odometer as loaded, to save it only when changed.
  int? _startingKm;

  bool get _isEdit => widget.editId != null;

  @override
  void initState() {
    super.initState();
    if (_isEdit) _load(widget.editId!);
  }

  Future<void> _load(String id) async {
    final repository = ref.read(vehicleRepositoryProvider);
    final vehicle = await repository.findById(id);
    final start = await repository.startingReading(id);
    if (!mounted) return;
    if (vehicle == null) {
      context.pop();
      return;
    }
    setState(() {
      _editing = vehicle;
      _type = vehicle.type;
      _fuel = vehicle.primaryFuel;
      _name.text = vehicle.name;
      _plate.text = vehicle.plate ?? '';
      if (start != null) {
        final f = ref.read(formattersProvider);
        _startingKm = f.distanceValue(start.odometerM).round();
        _odometer.text = ref.read(formattersProvider).digits('$_startingKm');
      }
    });
  }

  @override
  void dispose() {
    _name.dispose();
    _plate.dispose();
    _odometer.dispose();
    super.dispose();
  }

  Future<void> _save(FuelType fuel) async {
    final l = context.l10n;
    final f = ref.read(formattersProvider);
    final messenger = ScaffoldMessenger.of(context);
    final name = _name.text.trim();
    final plate = _plate.text.trim();
    final input = VehicleInput(
      name: name.isEmpty ? l.defaultVehicleName(_type) : name,
      type: _type,
      primaryFuel: fuel,
      plate: plate.isEmpty ? null : plate.toUpperCase(),
    );
    setState(() => _saving = true);
    try {
      final repository = ref.read(vehicleRepositoryProvider);
      final typed = double.tryParse(
        AppFormatters.normalizeDigits(_odometer.text),
      );
      int metres(double value) =>
          (UnitConversions.displayToKm(value, f.distanceUnit) * 1000).round();
      if (_isEdit) {
        await repository.update(widget.editId!, input);
        if (typed != null && typed.round() != _startingKm) {
          await repository.setStartingOdometer(widget.editId!, metres(typed));
        }
      } else {
        final id = await repository.add(input, odometerM: metres(typed ?? 0));
        // A new vehicle is the one the driver means to log for next.
        await ref
            .read(preferencesProvider.notifier)
            .change((p) => p.copyWith(activeVehicleId: id));
      }
      HapticFeedback.mediumImpact();
      showMessage(messenger, l.vehicleSaved);
      if (mounted) context.pop();
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final f = ref.watch(formattersProvider);
    final country = ref.watch(countryProfileProvider);
    final fuels = _type.fuelsFrom(country.fuelTypes);
    final fuel = _fuel != null && fuels.contains(_fuel) ? _fuel! : fuels.first;
    final loading = _isEdit && _editing == null;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: l.actionClose,
          icon: const Icon(Icons.close_rounded),
          onPressed: () => context.pop(),
        ),
        title: Text(_isEdit ? l.editVehicleTitle : l.addVehicleTitle),
        actions: [
          if (_editing case final vehicle?)
            IconButton(
              tooltip: l.actionDelete,
              icon: const Icon(Icons.delete_outline_rounded),
              onPressed: () async {
                final deleted = await deleteVehicleWithUndo(
                  context,
                  ref,
                  vehicle,
                );
                if (deleted && context.mounted) context.pop();
              },
            ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Expanded(
              child: loading
                  ? const SizedBox.shrink()
                  : SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(
                        DsSpacing.page,
                        DsSpacing.md,
                        DsSpacing.page,
                        DsSpacing.lg,
                      ),
                      child: VehicleFields(
                        type: _type,
                        onType: (type) => setState(() {
                          _type = type;
                          _fuel = type.fuelsFrom(country.fuelTypes).first;
                        }),
                        fuels: fuels,
                        fuel: fuel,
                        onFuel: (value) => setState(() => _fuel = value),
                        name: _name,
                        plate: _plate,
                        odometer: _odometer,
                        odometerLabel: _isEdit ? l.fieldStartingOdometer : null,
                        distanceLabel: l.distanceShort(f.distanceUnit),
                      ),
                    ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                DsSpacing.page,
                DsSpacing.xs,
                DsSpacing.page,
                DsSpacing.md,
              ),
              child: PillButton(
                label: l.actionSave,
                icon: Icons.check_rounded,
                expand: true,
                onPressed: _saving || loading ? null : () => _save(fuel),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
