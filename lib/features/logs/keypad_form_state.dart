import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/format/app_formatters.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/date_tile.dart';
import '../../core/widgets/keypad_field.dart';
import '../../core/widgets/numeric_keypad.dart';
import '../../data/db/app_database.dart';
import '../../domain/units.dart';
import 'log_form.dart';
import 'number_input.dart';

/// Shared state for the expense, service and odometer forms: number fields
/// typed on the keypad, a date and a note. [F] names the number fields.
abstract class KeypadFormState<W extends ConsumerStatefulWidget, F extends Enum>
    extends ConsumerState<W> {
  late final Map<F, NumberInput> inputs = createInputs();
  late F focused = initialField;
  late final Map<F, GlobalKey> _keys = {
    for (final field in inputs.keys) field: GlobalKey(),
  };
  final note = TextEditingController();
  final noteFocus = FocusNode();
  late DateTime at;
  bool saving = false;

  /// The vehicle an edited log belongs to, once loaded.
  Vehicle? editingVehicle;
  bool _odometerPrefilled = false;

  Map<F, NumberInput> createInputs();
  F get initialField;

  /// The id of the log being edited, or null when adding.
  String? get editId;
  bool get isEdit => editId != null;

  /// Whether the edited log has loaded.
  bool get loaded;

  @override
  void initState() {
    super.initState();
    at = ref.read(clockProvider)();
    noteFocus.addListener(_noteFocusChanged);
  }

  void _noteFocusChanged() => setState(() {});

  @override
  void dispose() {
    note.dispose();
    noteFocus
      ..removeListener(_noteFocusChanged)
      ..dispose();
    super.dispose();
  }

  /// The vehicle to log against: the edited log's, else the active one.
  Vehicle? vehicle() {
    if (isEdit) return editingVehicle;
    return switch (ref.watch(activeVehicleProvider)) {
      AsyncData(:final value) => value,
      _ => null,
    };
  }

  void focusField(F field) {
    noteFocus.unfocus();
    setState(() => focused = field);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final target = _keys[field]?.currentContext;
      if (target == null || !target.mounted) return;
      Scrollable.ensureVisible(
        target,
        duration: DsMotion.of(context, DsMotion.fast),
        curve: DsMotion.standard,
        alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
      );
    });
  }

  /// The number pad, hidden while the note has the phone's keyboard up.
  NumericKeypad? keypad(AppFormatters f) {
    if (noteFocus.hasFocus) return null;
    final input = inputs[focused]!;
    return NumericKeypad(
      onKey: (key) => setState(() => input.key(key)),
      onClear: () => setState(input.clear),
      digitStyle: f.digitStyle,
      allowDecimal: input.decimals > 0,
      keyHeight: keypadKeyHeight(context),
    );
  }

  Widget numberField(
    F which,
    String label,
    AppFormatters f, {
    String? prefix,
    String? suffix,
    bool large = false,
    bool group = true,
    String? estimatedLabel,
  }) {
    final input = inputs[which]!;
    return KeypadField(
      key: _keys[which],
      label: label,
      value: input.display(f, group: group),
      prefix: prefix,
      suffix: suffix,
      large: large,
      focused: focused == which && !noteFocus.hasFocus,
      calculatedLabel: input.estimated ? estimatedLabel : null,
      placeholder: f.digits('0'),
      onTap: () {
        HapticFeedback.selectionClick();
        focusField(which);
      },
    );
  }

  Widget dateField(AppFormatters f, String label) {
    final now = ref.read(clockProvider)();
    return DateTile(
      label: label,
      value: logDateLabel(context, f, at, now),
      onTap: () async {
        noteFocus.unfocus();
        final picked = await pickLogDate(context, current: at, now: now);
        if (picked != null && mounted) setState(() => at = picked);
      },
    );
  }

  /// Distances as loaded for editing: shown text and exact metres. Left
  /// unchanged, the exact value is saved, not one rounded through miles.
  final _loadedDistances = <F, (String, int)>{};

  /// Metres from an odometer typed in the user's unit, or null when blank.
  int? metresFrom(F field, AppFormatters f) {
    final input = inputs[field]!;
    if (input.isEmpty) return null;
    final loaded = _loadedDistances[field];
    if (loaded != null && loaded.$1 == input.raw) return loaded.$2;
    return (UnitConversions.displayToKm(input.value, f.distanceUnit) * 1000)
        .round();
  }

  /// Shows [metres] in [field] in the user's unit.
  void setDistance(
    F field,
    int? metres,
    AppFormatters f, {
    bool estimate = false,
  }) {
    final input = inputs[field]!
      ..set(
        metres == null ? null : f.distanceValue(metres).roundToDouble(),
        estimate: estimate,
      );
    if (metres != null && !estimate) {
      _loadedDistances[field] = (input.raw, metres);
    }
  }

  /// Once, when adding: suggests today's odometer in [field] from the last
  /// reading plus the average daily distance.
  void prefillOdometerOnce(F field, Vehicle? vehicle) {
    if (isEdit || vehicle == null || _odometerPrefilled) return;
    _odometerPrefilled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final timeline = await ref
          .read(vehicleRepositoryProvider)
          .timeline(vehicle.id);
      final expected = timeline.expectedAt(at.toUtc());
      if (!mounted || expected == null || !inputs[field]!.isEmpty) return;
      setState(
        () => setDistance(
          field,
          expected,
          ref.read(formattersProvider),
          estimate: true,
        ),
      );
    });
  }

  String? get noteOrNull {
    final text = note.text.trim();
    return text.isEmpty ? null : text;
  }
}
