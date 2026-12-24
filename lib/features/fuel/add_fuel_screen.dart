import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/l10n/labels.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/date_tile.dart';
import '../../core/widgets/ds_card.dart';
import '../../core/widgets/keypad_field.dart';
import '../../core/widgets/numeric_keypad.dart';
import '../../core/widgets/undo_snack_bar.dart';
import '../../data/db/app_database.dart';
import '../../data/repositories/fuel_log_repository.dart';
import '../../domain/country/currency.dart';
import '../../domain/enums.dart';
import '../../domain/units.dart';
import '../logs/log_form.dart';
import '../logs/odometer_check.dart';
import 'fuel_entry.dart';

/// Log a fill-up in a few taps: type what you paid, the rest is worked out.
/// With [editId] the same screen edits a saved fill-up.
class AddFuelScreen extends ConsumerStatefulWidget {
  const AddFuelScreen({super.key, this.editId});

  final String? editId;

  @override
  ConsumerState<AddFuelScreen> createState() => _AddFuelScreenState();
}

class _AddFuelScreenState extends ConsumerState<AddFuelScreen> {
  final _entry = FuelEntry();
  FuelField _focused = FuelField.amount;

  /// One key per field so the form can scroll the one being typed into
  /// above the keypad; on a 5.5-inch phone the keypad covers part of it.
  final _fieldKeys = {for (final field in FuelField.values) field: GlobalKey()};
  FuelType? _fuel;
  bool _fullTank = true;
  bool _missedPrevious = false;
  bool _saving = false;
  bool _pricePrefilled = false;
  bool _odometerPrefilled = false;
  late DateTime _at;

  /// The fill-up being edited and its vehicle, once loaded.
  FuelLog? _editing;
  Vehicle? _editingVehicle;

  /// Each field as first shown when editing. A field left as it was keeps
  /// its exact saved value: showing rounds (3 decimals to 2, km to miles).
  Map<FuelField, String> _loadedRaw = const {};

  bool get _isEdit => widget.editId != null;

  @override
  void initState() {
    super.initState();
    _entry.amountDecimals = ref.read(formattersProvider).currency.minorDigits;
    _at = ref.read(clockProvider)();
    if (_isEdit) _loadForEdit(widget.editId!);
  }

  Future<void> _loadForEdit(String id) async {
    final log = await ref.read(fuelLogRepositoryProvider).findById(id);
    final vehicle = log == null
        ? null
        : await ref.read(vehicleRepositoryProvider).findById(log.vehicleId);
    if (!mounted) return;
    if (log == null || vehicle == null) {
      context.pop();
      return;
    }
    final f = ref.read(formattersProvider);
    final currency = CurrencyInfo.of(log.currency);
    setState(() {
      _editing = log;
      _editingVehicle = vehicle;
      _fuel = log.fuelType;
      _fullTank = log.isFullTank;
      _missedPrevious = log.missedPrevious;
      _at = log.filledAt.toLocal();
      _entry
        ..amountDecimals = currency.minorDigits
        ..load(
          amount: currency.toMajor(log.totalMinor),
          price: log.unitPriceMilli / 1000,
          quantity: log.quantityMilli / 1000,
          odometer: f.distanceValue(log.odometerM).round(),
        );
      _loadedRaw = {for (final f in FuelField.values) f: _entry.raw(f)};
    });
  }

  /// Suggests today's odometer: the last reading plus the average daily
  /// distance since.
  Future<void> _prefillOdometer(Vehicle vehicle) async {
    final timeline = await ref
        .read(vehicleRepositoryProvider)
        .timeline(vehicle.id);
    final expected = timeline.expectedAt(_at.toUtc());
    if (!mounted || expected == null) return;
    final f = ref.read(formattersProvider);
    setState(
      () => _entry.setEstimatedOdometer(f.distanceValue(expected).round()),
    );
  }

  void _focus(FuelField field) {
    setState(() => _focused = field);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final target = _fieldKeys[field]?.currentContext;
      if (target == null || !target.mounted) return;
      Scrollable.ensureVisible(
        target,
        duration: DsMotion.of(context, DsMotion.fast),
        curve: DsMotion.standard,
        alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
      );
    });
  }

  Future<void> _prefillPrice(FuelType fuel) async {
    final milli = await ref.read(suggestedFuelPriceProvider(fuel).future);
    if (!mounted || milli == null || _entry.touched(FuelField.price)) return;
    setState(() {
      _entry.setPrefilledPrice(milli);
      _pricePrefilled = true;
    });
  }

  void _selectFuel(FuelType fuel) {
    if (_fuel == fuel) return;
    setState(() {
      _fuel = fuel;
      if (_pricePrefilled && !_entry.touched(FuelField.price)) {
        _entry.clearPrice();
      }
    });
    _prefillPrice(fuel);
  }

  void _onKey(String key) {
    setState(() {
      if (key == NumericKeypad.backspace) {
        _entry.backspace(_focused);
      } else {
        _entry.type(_focused, key);
      }
    });
  }

  Future<void> _pickDate() async {
    final picked = await pickLogDate(
      context,
      current: _at,
      now: ref.read(clockProvider)(),
    );
    if (picked != null && mounted) setState(() => _at = picked);
  }

  Future<void> _save(Vehicle vehicle, FuelType fuel) async {
    final l = context.l10n;
    final f = ref.read(formattersProvider);
    final messenger = ScaffoldMessenger.of(context);

    final amount = _entry.value(FuelField.amount);
    final price = _entry.value(FuelField.price);
    final quantity = _entry.value(FuelField.quantity);
    if (amount <= 0) {
      _focus(FuelField.amount);
      showMessage(messenger, l.amountRequired);
      return;
    }
    if (price <= 0 && quantity <= 0) {
      _focus(FuelField.price);
      showMessage(messenger, l.quantityRequired);
      return;
    }

    final editing = _editing;
    bool unchanged(FuelField field) =>
        editing != null && _entry.raw(field) == _loadedRaw[field];
    final odometer = _entry.value(FuelField.odometer);
    final odometerM = unchanged(FuelField.odometer)
        ? editing!.odometerM
        : odometer > 0
        ? (UnitConversions.displayToKm(odometer, f.distanceUnit) * 1000).round()
        : editing?.odometerM ?? vehicle.odometerM;

    setState(() => _saving = true);
    try {
      final decision = await checkOdometer(
        context,
        ref,
        vehicleId: vehicle.id,
        at: _at,
        odometerM: odometerM,
        editingId: widget.editId,
      );
      if (decision == OdometerDecision.fix) {
        _focus(FuelField.odometer);
        return;
      }
      final currency = _editing == null
          ? f.currency
          : CurrencyInfo.of(_editing!.currency);
      final input = FuelLogInput(
        vehicleId: vehicle.id,
        filledAt: _at,
        odometerM: odometerM,
        fuelType: fuel,
        quantityMilli: unchanged(FuelField.quantity)
            ? editing!.quantityMilli
            : (quantity * 1000).round(),
        unitPriceMilli: unchanged(FuelField.price)
            ? editing!.unitPriceMilli
            : (price * 1000).round(),
        totalMinor: unchanged(FuelField.amount)
            ? editing!.totalMinor
            : currency.toMinor(amount),
        currency: currency.code,
        isFullTank: _fullTank,
        missedPrevious: _missedPrevious,
        note: _editing?.note,
      );
      final repository = ref.read(fuelLogRepositoryProvider);
      final meterReset = decision == OdometerDecision.meterReset;
      if (_isEdit) {
        await repository.update(widget.editId!, input, meterReset: meterReset);
      } else {
        await repository.add(input, meterReset: meterReset);
      }
      ref.invalidate(suggestedFuelPriceProvider(fuel));
      HapticFeedback.mediumImpact();
      showMessage(messenger, _isEdit ? l.changesSaved : l.fuelSaved);
      if (mounted) context.pop();
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final f = ref.watch(formattersProvider);
    final active = switch (ref.watch(activeVehicleProvider)) {
      AsyncData(:final value) => value,
      _ => null,
    };
    final vehicle = _isEdit ? _editingVehicle : active;
    final country = ref.watch(countryProfileProvider);
    final fuels = (vehicle?.type ?? VehicleType.car).fuelsFrom(
      country.fuelTypes,
    );

    if (!_isEdit && vehicle != null) {
      if (_fuel == null) {
        _fuel = fuels.contains(vehicle.primaryFuel)
            ? vehicle.primaryFuel
            : fuels.first;
        WidgetsBinding.instance.addPostFrameCallback(
          (_) => _prefillPrice(_fuel!),
        );
      }
      if (!_odometerPrefilled) {
        _odometerPrefilled = true;
        WidgetsBinding.instance.addPostFrameCallback(
          (_) => _prefillOdometer(vehicle),
        );
      }
    }
    final fuel = _fuel ?? fuels.first;
    // A fuel this country's list no longer has (edited after a move) still
    // shows, so editing never changes it by accident.
    final fuelOptions = fuels.contains(fuel) ? fuels : [...fuels, fuel];
    final unit = l.energyUnit(fuel.unit);
    final loading = _isEdit && _editing == null;

    Widget field(
      FuelField which,
      String label, {
      String? prefix,
      String? suffix,
      bool large = false,
    }) {
      final estimated = which == FuelField.odometer && _entry.odometerEstimated;
      return KeypadField(
        key: _fieldKeys[which],
        label: label,
        value: _entry.display(which, f),
        prefix: prefix,
        suffix: suffix,
        large: large,
        focused: _focused == which,
        calculatedLabel: estimated
            ? l.estimatedLabel
            : _entry.isDerived(which)
            ? l.calculatedLabel
            : null,
        placeholder: f.digits('0'),
        onTap: () {
          HapticFeedback.selectionClick();
          _focus(which);
        },
      );
    }

    return LogFormScaffold(
      title: _isEdit ? l.editFuelTitle : l.addFuelTitle,
      hasVehicle: vehicle != null || _isEdit,
      onSave: vehicle == null || _saving || loading
          ? null
          : () => _save(vehicle, fuel),
      keypad: NumericKeypad(
        onKey: _onKey,
        onClear: () => setState(() => _entry.clear(_focused)),
        digitStyle: f.digitStyle,
        allowDecimal: _focused != FuelField.odometer,
        keyHeight: keypadKeyHeight(context),
      ),
      children: loading
          ? const []
          : [
              if (fuelOptions.length > 1) ...[
                ChipStrip<FuelType>(
                  options: fuelOptions,
                  selected: fuel,
                  label: l.fuel,
                  onSelected: _selectFuel,
                ),
                const SizedBox(height: DsSpacing.md),
              ],
              field(
                FuelField.amount,
                l.fieldAmountPaid,
                prefix: f.currency.symbol,
                large: true,
              ),
              const SizedBox(height: DsSpacing.sm),
              Row(
                children: [
                  Expanded(
                    child: field(
                      FuelField.price,
                      l.fieldPricePerUnit(unit),
                      prefix: f.currency.symbol,
                    ),
                  ),
                  const SizedBox(width: DsSpacing.sm),
                  Expanded(
                    child: field(
                      FuelField.quantity,
                      l.fieldQuantity,
                      suffix: unit,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: DsSpacing.sm),
              field(
                FuelField.odometer,
                l.fieldOdometerOptional,
                suffix: l.distanceShort(f.distanceUnit),
              ),
              const SizedBox(height: DsSpacing.sm),
              DsCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    SwitchListTile(
                      value: _fullTank,
                      onChanged: (value) => setState(() => _fullTank = value),
                      title: Text(l.fullTankTitle),
                      subtitle: Text(l.fullTankBody),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(DsRadii.card),
                      ),
                    ),
                    const Divider(height: 1),
                    SwitchListTile(
                      value: _missedPrevious,
                      onChanged: (value) =>
                          setState(() => _missedPrevious = value),
                      title: Text(l.missedFillTitle),
                      subtitle: Text(l.missedFillBody),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(DsRadii.card),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: DsSpacing.sm),
              DateTile(
                label: l.fieldDate,
                value: logDateLabel(context, f, _at, ref.read(clockProvider)()),
                onTap: _pickDate,
              ),
            ],
    );
  }
}
