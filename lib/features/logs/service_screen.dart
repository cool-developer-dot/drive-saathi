import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/l10n/labels.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/undo_snack_bar.dart';
import '../../core/widgets/vehicle_fields.dart';
import '../../data/db/app_database.dart';
import '../../data/repositories/service_repository.dart';
import '../../domain/country/currency.dart';
import '../../domain/enums.dart';
import 'keypad_form_state.dart';
import 'log_form.dart';
import 'number_input.dart';
import 'odometer_check.dart';

enum _Field { odometer, cost }

/// Log work done on the vehicle: an oil change, tyres, brakes.
class ServiceScreen extends ConsumerStatefulWidget {
  const ServiceScreen({super.key, this.editId});

  final String? editId;

  @override
  ConsumerState<ServiceScreen> createState() => _ServiceScreenState();
}

class _ServiceScreenState extends KeypadFormState<ServiceScreen, _Field> {
  ServiceKind _kind = ServiceKind.oilChange;
  ServiceRecord? _editing;

  @override
  String? get editId => widget.editId;

  @override
  bool get loaded => _editing != null;

  @override
  _Field get initialField => _Field.odometer;

  @override
  Map<_Field, NumberInput> createInputs() => {
    _Field.odometer: NumberInput(maxIntegerDigits: 9),
    _Field.cost: NumberInput(
      decimals: ref.read(formattersProvider).currency.minorDigits,
    ),
  };

  @override
  void initState() {
    super.initState();
    if (isEdit) _load(widget.editId!);
  }

  Future<void> _load(String id) async {
    final service = await ref.read(serviceRepositoryProvider).findById(id);
    final vehicle = service == null
        ? null
        : await ref.read(vehicleRepositoryProvider).findById(service.vehicleId);
    if (!mounted) return;
    if (service == null || vehicle == null) {
      context.pop();
      return;
    }
    final f = ref.read(formattersProvider);
    setState(() {
      _editing = service;
      editingVehicle = vehicle;
      _kind = service.kind;
      at = service.performedAt.toLocal();
      setDistance(_Field.odometer, service.odometerM, f);
      if (service.costMinor case final cost?) {
        final currency = CurrencyInfo.of(service.currency ?? f.currency.code);
        inputs[_Field.cost]!
          ..decimals = currency.minorDigits
          ..set(currency.toMajor(cost));
      }
      note.text = service.note ?? '';
    });
  }

  Future<void> _save(Vehicle vehicle) async {
    final l = context.l10n;
    final f = ref.read(formattersProvider);
    final messenger = ScaffoldMessenger.of(context);
    final odometerM = metresFrom(_Field.odometer, f);
    final cost = inputs[_Field.cost]!.value;

    setState(() => saving = true);
    try {
      var decision = OdometerDecision.ok;
      if (odometerM != null) {
        decision = await checkOdometer(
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
      }
      final currency = _editing?.currency == null
          ? f.currency
          : CurrencyInfo.of(_editing!.currency!);
      final input = ServiceInput(
        vehicleId: vehicle.id,
        performedAt: at,
        kind: _kind,
        odometerM: odometerM,
        costMinor: cost > 0 ? currency.toMinor(cost) : null,
        currency: cost > 0 ? currency.code : null,
        note: noteOrNull,
      );
      final repository = ref.read(serviceRepositoryProvider);
      final meterReset = decision == OdometerDecision.meterReset;
      if (isEdit) {
        await repository.update(widget.editId!, input, meterReset: meterReset);
      } else {
        await repository.add(input, meterReset: meterReset);
      }
      HapticFeedback.mediumImpact();
      showMessage(messenger, isEdit ? l.changesSaved : l.serviceSaved);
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

    return LogFormScaffold(
      title: isEdit ? l.editServiceTitle : l.addServiceTitle,
      hasVehicle: vehicle != null || isEdit,
      onSave: vehicle == null || saving || loading
          ? null
          : () => _save(vehicle),
      keypad: keypad(f),
      children: loading
          ? const []
          : [
              const SizedBox(height: DsSpacing.xs),
              FieldLabel(l.fieldServiceKind),
              Wrap(
                spacing: DsSpacing.xs,
                runSpacing: DsSpacing.xs,
                children: [
                  for (final kind in ServiceKind.values)
                    ChoiceChip(
                      label: Text(l.serviceKind(kind)),
                      selected: kind == _kind,
                      showCheckmark: false,
                      onSelected: (_) => setState(() => _kind = kind),
                    ),
                ],
              ),
              const SizedBox(height: DsSpacing.md),
              dateField(f, l.fieldDate),
              const SizedBox(height: DsSpacing.sm),
              numberField(
                _Field.odometer,
                l.fieldOdometerOptional,
                f,
                suffix: l.distanceShort(f.distanceUnit),
              ),
              const SizedBox(height: DsSpacing.sm),
              numberField(
                _Field.cost,
                l.fieldCostOptional,
                f,
                prefix: f.currency.symbol,
              ),
              const SizedBox(height: DsSpacing.sm),
              NoteField(controller: note, focusNode: noteFocus),
            ],
    );
  }
}
