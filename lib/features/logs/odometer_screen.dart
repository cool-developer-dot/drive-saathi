import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/l10n/labels.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/undo_snack_bar.dart';
import '../../data/db/app_database.dart';
import '../../data/repositories/odometer_repository.dart';
import 'keypad_form_state.dart';
import 'log_form.dart';
import 'number_input.dart';
import 'odometer_check.dart';

enum _Field { odometer }

/// Note what the meter shows, between fill-ups.
class OdometerScreen extends ConsumerStatefulWidget {
  const OdometerScreen({super.key, this.editId});

  final String? editId;

  @override
  ConsumerState<OdometerScreen> createState() => _OdometerScreenState();
}

class _OdometerScreenState extends KeypadFormState<OdometerScreen, _Field> {
  OdometerReading? _editing;

  @override
  String? get editId => widget.editId;

  @override
  bool get loaded => _editing != null;

  @override
  _Field get initialField => _Field.odometer;

  @override
  Map<_Field, NumberInput> createInputs() => {
    _Field.odometer: NumberInput(maxIntegerDigits: 9),
  };

  @override
  void initState() {
    super.initState();
    if (isEdit) _load(widget.editId!);
  }

  Future<void> _load(String id) async {
    final reading = await ref.read(odometerRepositoryProvider).findById(id);
    final vehicle = reading == null
        ? null
        : await ref.read(vehicleRepositoryProvider).findById(reading.vehicleId);
    if (!mounted) return;
    if (reading == null || vehicle == null) {
      context.pop();
      return;
    }
    setState(() {
      _editing = reading;
      editingVehicle = vehicle;
      at = reading.readAt.toLocal();
      setDistance(
        _Field.odometer,
        reading.odometerM,
        ref.read(formattersProvider),
      );
      note.text = reading.note ?? '';
    });
  }

  Future<void> _save(Vehicle vehicle) async {
    final l = context.l10n;
    final f = ref.read(formattersProvider);
    final messenger = ScaffoldMessenger.of(context);
    final odometerM = metresFrom(_Field.odometer, f);
    if (odometerM == null) {
      focusField(_Field.odometer);
      showMessage(messenger, l.odometerRequired);
      return;
    }

    setState(() => saving = true);
    try {
      final decision = await checkOdometer(
        context,
        ref,
        vehicleId: vehicle.id,
        at: at,
        odometerM: odometerM,
        editingId: widget.editId,
      );
      if (decision == OdometerDecision.fix) {
        focusField(_Field.odometer);
        return;
      }
      final input = OdometerInput(
        vehicleId: vehicle.id,
        readAt: at,
        odometerM: odometerM,
        note: noteOrNull,
        meterReset:
            decision == OdometerDecision.meterReset ||
            (_editing?.meterReset ?? false),
      );
      final repository = ref.read(odometerRepositoryProvider);
      if (isEdit) {
        await repository.update(widget.editId!, input);
      } else {
        await repository.add(input);
      }
      HapticFeedback.mediumImpact();
      showMessage(messenger, isEdit ? l.changesSaved : l.odometerSaved);
      if (mounted) context.pop();
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final f = ref.watch(formattersProvider);
    final vehicle = this.vehicle();
    final loading = isEdit && !loaded;
    prefillOdometerOnce(_Field.odometer, vehicle);

    return LogFormScaffold(
      title: isEdit ? l.editOdometerTitle : l.addOdometerTitle,
      hasVehicle: vehicle != null || isEdit,
      onSave: vehicle == null || saving || loading
          ? null
          : () => _save(vehicle),
      keypad: keypad(f),
      children: loading
          ? const []
          : [
              const SizedBox(height: DsSpacing.xs),
              numberField(
                _Field.odometer,
                l.fieldOdometer,
                f,
                suffix: l.distanceShort(f.distanceUnit),
                large: true,
                estimatedLabel: l.estimatedLabel,
              ),
              const SizedBox(height: DsSpacing.sm),
              dateField(f, l.fieldDate),
              const SizedBox(height: DsSpacing.sm),
              NoteField(controller: note, focusNode: noteFocus),
            ],
    );
  }
}
