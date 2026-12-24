import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/format/app_formatters.dart';
import '../../core/l10n/labels.dart';
import '../../core/theme/ds_colors.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/date_tile.dart';
import '../../core/widgets/undo_snack_bar.dart';
import '../../core/widgets/vehicle_fields.dart';
import '../../data/db/app_database.dart';
import '../../data/repositories/reminder_repository.dart';
import '../../data/statistics/usage_statistics.dart';
import '../../domain/enums.dart';
import '../../domain/reminder_presets.dart';
import '../../domain/reminders.dart';
import '../../l10n/gen/app_localizations.dart';
import '../logs/keypad_form_state.dart';
import '../logs/log_form.dart';
import '../logs/number_input.dart';
import 'alerts_ui.dart';
import 'reminder_text.dart';

enum _Field { dueOdometer, repeatDistance }

/// What a reminder counts towards: a date, an odometer reading, or both.
enum TrackBy {
  date,
  distance,
  both;

  bool get usesDate => this != distance;
  bool get usesDistance => this != date;

  String label(AppLocalizations l) => switch (this) {
    date => l.trackByDate,
    distance => l.trackByDistance,
    both => l.trackByBoth,
  };
}

/// How often a date reminder repeats, in days; null is once.
const repeatDayOptions = <int?>[null, 30, 91, 182, 365];

String repeatDaysLabel(AppLocalizations l, AppFormatters f, int? days) =>
    switch (days) {
      null => l.repeatOnce,
      365 => l.repeatEveryYear,
      30 => f.digits(l.repeatEveryMonths(1)),
      91 => f.digits(l.repeatEveryMonths(3)),
      182 => f.digits(l.repeatEveryMonths(6)),
      _ => f.digits(l.repeatEveryDays(days)),
    };

/// Add or edit a reminder: by date, by odometer, or both, with presets
/// per vehicle type.
class ReminderFormScreen extends ConsumerStatefulWidget {
  const ReminderFormScreen({super.key, this.editId, this.vehicleId});

  final String? editId;

  /// The vehicle to add for; the active one when null.
  final String? vehicleId;

  @override
  ConsumerState<ReminderFormScreen> createState() => _ReminderFormState();
}

class _ReminderFormState extends KeypadFormState<ReminderFormScreen, _Field> {
  Reminder? _editing;
  String? _vehicleId;
  ReminderKind? _kind;
  TrackBy _track = TrackBy.date;
  late DateTime _dueDate;
  int? _repeatDays;
  bool _enabled = true;
  bool _presetApplied = false;
  bool _odometerMissing = false;
  final _title = TextEditingController();

  @override
  String? get editId => widget.editId;

  @override
  bool get loaded => _editing != null;

  @override
  _Field get initialField => _Field.dueOdometer;

  @override
  Map<_Field, NumberInput> createInputs() => {
    _Field.dueOdometer: NumberInput(maxIntegerDigits: 9),
    _Field.repeatDistance: NumberInput(maxIntegerDigits: 7),
  };

  @override
  void initState() {
    super.initState();
    _dueDate = at;
    _vehicleId = widget.vehicleId;
    if (isEdit) _load(widget.editId!);
  }

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  Future<void> _load(String id) async {
    final row = await ref.read(reminderRepositoryProvider).findById(id);
    final vehicle = row == null
        ? null
        : await ref.read(vehicleRepositoryProvider).findById(row.vehicleId);
    if (!mounted) return;
    if (row == null || vehicle == null) {
      context.pop();
      return;
    }
    final f = ref.read(formattersProvider);
    setState(() {
      _editing = row;
      editingVehicle = vehicle;
      _vehicleId = vehicle.id;
      _kind = row.kind;
      _title.text = row.customTitle ?? '';
      final hasDate = row.dueAt != null || row.repeatDays != null;
      final hasKm = row.dueOdometerM != null || row.repeatDistanceM != null;
      _track = hasDate && hasKm
          ? TrackBy.both
          : hasKm
          ? TrackBy.distance
          : TrackBy.date;
      if (row.dueAt case final due?) {
        _dueDate = DateTime(due.year, due.month, due.day, at.hour, at.minute);
      }
      _repeatDays = row.repeatDays;
      _enabled = row.isEnabled;
      setDistance(_Field.dueOdometer, row.dueOdometerM, f);
      setDistance(_Field.repeatDistance, row.repeatDistanceM, f);
      _presetApplied = true;
    });
  }

  Vehicle? _vehicle(List<Vehicle> vehicles) {
    if (isEdit) return editingVehicle;
    final active = ref.watch(activeVehicleProvider).value;
    return vehicles.where((v) => v.id == _vehicleId).firstOrNull ??
        active ??
        vehicles.firstOrNull;
  }

  List<ReminderKind> _kindsFor(Vehicle vehicle) => ReminderPresets.kindsFor(
    vehicle.type,
    annualTax: ref.read(countryProfileProvider).annualTax,
  );

  /// Fills the form with the usual interval for [kind] on [vehicle].
  void _applyPreset(Vehicle vehicle, ReminderKind kind) {
    final f = ref.read(formattersProvider);
    final preset = ReminderPresets.defaultsFor(kind, vehicle.type);
    final km = preset.repeatDistanceM;
    final days = preset.repeatDays;
    _kind = kind;
    _track = km != null && days != null
        ? TrackBy.both
        : km != null
        ? TrackBy.distance
        : TrackBy.date;
    _repeatDays = days;
    _dueDate = at.add(Duration(days: days ?? 30));
    setDistance(_Field.repeatDistance, km, f);
    setDistance(
      _Field.dueOdometer,
      km != null && vehicle.odometerM > 0 ? vehicle.odometerM + km : null,
      f,
    );
    _odometerMissing = false;
  }

  Future<void> _pickDueDate() async {
    noteFocus.unfocus();
    final now = ref.read(clockProvider)();
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate,
      firstDate: DateTime(now.year - 5),
      lastDate: DateTime(now.year + 10, 12, 31),
      currentDate: now,
    );
    if (picked != null && mounted) setState(() => _dueDate = picked);
  }

  Future<void> _save(Vehicle vehicle) async {
    final l = context.l10n;
    final f = ref.read(formattersProvider);
    final messenger = ScaffoldMessenger.of(context);
    final kind = _kind ?? _kindsFor(vehicle).first;
    final dueOdometerM = metresFrom(_Field.dueOdometer, f);
    final repeatM = metresFrom(_Field.repeatDistance, f);

    if (_track.usesDistance && (dueOdometerM == null || dueOdometerM <= 0)) {
      setState(() => _odometerMissing = true);
      focusField(_Field.dueOdometer);
      return;
    }

    setState(() => saving = true);
    try {
      final input = ReminderInput(
        vehicleId: vehicle.id,
        kind: kind,
        customTitle: _title.text,
        dueDate: _track.usesDate ? ReminderRules.day(_dueDate) : null,
        dueOdometerM: _track.usesDistance ? dueOdometerM : null,
        repeatDays: _track.usesDate ? _repeatDays : null,
        repeatDistanceM: _track.usesDistance && (repeatM ?? 0) > 0
            ? repeatM
            : null,
        isEnabled: _enabled,
      );
      final repository = ref.read(reminderRepositoryProvider);
      if (isEdit) {
        await repository.update(widget.editId!, input);
      } else {
        await repository.add(input);
        ref.read(usageStatisticsProvider).count(UsageEvent.reminderCreated);
      }
      HapticFeedback.mediumImpact();
      showMessage(messenger, isEdit ? l.changesSaved : l.reminderSaved);
      if (!mounted) return;
      if (!isEdit && _enabled) await askForAlertsOnFirstReminder(context, ref);
      if (mounted) context.pop();
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final f = ref.watch(formattersProvider);
    final colors = context.ds;
    final text = Theme.of(context).textTheme;
    final vehicles = ref.watch(vehiclesProvider).value ?? const <Vehicle>[];
    final vehicle = _vehicle(vehicles);
    final loading = isEdit && !loaded;
    final distanceUnit = l.distanceShort(f.distanceUnit);

    if (!isEdit && vehicle != null && !_presetApplied) {
      _presetApplied = true;
      _vehicleId = vehicle.id;
      _applyPreset(vehicle, _kindsFor(vehicle).first);
    }
    final kinds = vehicle == null ? const <ReminderKind>[] : _kindsFor(vehicle);
    final repeatOptions = [
      ...repeatDayOptions,
      if (!repeatDayOptions.contains(_repeatDays)) _repeatDays,
    ];

    return LogFormScaffold(
      title: isEdit ? l.editReminderTitle : l.addReminderTitle,
      hasVehicle: vehicle != null || isEdit,
      onSave: vehicle == null || saving || loading
          ? null
          : () => _save(vehicle),
      keypad: _track.usesDistance ? keypad(f) : null,
      children: loading || vehicle == null
          ? const []
          : [
              const SizedBox(height: DsSpacing.xs),
              if (!isEdit && vehicles.length > 1) ...[
                FieldLabel(l.navVehicles),
                ChipStrip<Vehicle>(
                  options: vehicles,
                  selected: vehicle,
                  label: (v) => v.name,
                  onSelected: (v) => setState(() {
                    _vehicleId = v.id;
                    final available = _kindsFor(v);
                    _applyPreset(
                      v,
                      available.contains(_kind) ? _kind! : available.first,
                    );
                  }),
                ),
                const SizedBox(height: DsSpacing.md),
              ],
              FieldLabel(l.fieldReminderKind),
              ChipStrip<ReminderKind>(
                options: kinds,
                selected: _kind,
                label: l.reminder,
                onSelected: (kind) => setState(() {
                  if (isEdit) {
                    _kind = kind;
                  } else {
                    _applyPreset(vehicle, kind);
                  }
                }),
              ),
              if (_kind == ReminderKind.custom) ...[
                const SizedBox(height: DsSpacing.md),
                TextField(
                  controller: _title,
                  focusNode: noteFocus,
                  maxLength: 60,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(
                    labelText: l.fieldReminderName,
                    hintText: l.fieldReminderNameHint,
                    counterText: '',
                  ),
                ),
              ],
              const SizedBox(height: DsSpacing.md),
              FieldLabel(l.fieldTrackBy),
              SegmentedButton<TrackBy>(
                segments: [
                  for (final t in TrackBy.values)
                    ButtonSegment(value: t, label: Text(t.label(l))),
                ],
                selected: {_track},
                showSelectedIcon: false,
                onSelectionChanged: (s) => setState(() {
                  _track = s.first;
                  _odometerMissing = false;
                }),
              ),
              if (_track.usesDate) ...[
                const SizedBox(height: DsSpacing.md),
                DateTile(
                  label: l.fieldDueDate,
                  value: logDateLabel(
                    context,
                    f,
                    _dueDate,
                    ref.read(clockProvider)(),
                  ),
                  onTap: _pickDueDate,
                ),
                const SizedBox(height: DsSpacing.sm),
                FieldLabel(l.fieldRepeats),
                ChipStrip<int?>(
                  options: repeatOptions,
                  selected: _repeatDays,
                  label: (days) => repeatDaysLabel(l, f, days),
                  onSelected: (days) => setState(() => _repeatDays = days),
                ),
              ],
              if (_track.usesDistance) ...[
                const SizedBox(height: DsSpacing.md),
                numberField(
                  _Field.dueOdometer,
                  l.fieldDueOdometer,
                  f,
                  suffix: distanceUnit,
                ),
                Padding(
                  padding: const EdgeInsetsDirectional.only(
                    start: DsSpacing.xs,
                    top: DsSpacing.xxs,
                  ),
                  child: Text(
                    _odometerMissing
                        ? l.errorDueOdometer
                        : l.odometerNow(
                            f.distance(
                              vehicle.odometerM,
                              unitLabel: distanceUnit,
                            ),
                          ),
                    style: text.bodySmall?.copyWith(
                      color: _odometerMissing
                          ? colors.overdue
                          : colors.textSecondary,
                    ),
                  ),
                ),
                const SizedBox(height: DsSpacing.sm),
                numberField(
                  _Field.repeatDistance,
                  l.fieldRepeatDistance,
                  f,
                  suffix: distanceUnit,
                ),
              ],
              const SizedBox(height: DsSpacing.sm),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(l.fieldReminderOn),
                value: _enabled,
                onChanged: (on) => setState(() => _enabled = on),
              ),
            ],
    );
  }
}

/// Saves when a reminder was done and shows when it is due next.
class MarkDoneScreen extends ConsumerStatefulWidget {
  const MarkDoneScreen({super.key, required this.reminderId});

  final String reminderId;

  @override
  ConsumerState<MarkDoneScreen> createState() => _MarkDoneState();
}

enum _DoneField { odometer }

class _MarkDoneState extends KeypadFormState<MarkDoneScreen, _DoneField> {
  Reminder? _reminder;

  @override
  String? get editId => widget.reminderId;

  @override
  bool get loaded => _reminder != null;

  @override
  _DoneField get initialField => _DoneField.odometer;

  @override
  Map<_DoneField, NumberInput> createInputs() => {
    _DoneField.odometer: NumberInput(maxIntegerDigits: 9),
  };

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final row = await ref
        .read(reminderRepositoryProvider)
        .findById(widget.reminderId);
    final vehicle = row == null
        ? null
        : await ref.read(vehicleRepositoryProvider).findById(row.vehicleId);
    if (!mounted) return;
    if (row == null || vehicle == null) {
      context.pop();
      return;
    }
    setState(() {
      _reminder = row;
      editingVehicle = vehicle;
      if (vehicle.odometerM > 0) {
        setDistance(
          _DoneField.odometer,
          vehicle.odometerM,
          ref.read(formattersProvider),
        );
      }
    });
  }

  Future<void> _save(Reminder reminder) async {
    final l = context.l10n;
    final f = ref.read(formattersProvider);
    final messenger = ScaffoldMessenger.of(context);
    final repository = ref.read(reminderRepositoryProvider);
    setState(() => saving = true);
    try {
      final undo = await repository.markDone(
        reminder.id,
        doneDay: at,
        odometerM: metresFrom(_DoneField.odometer, f),
      );
      HapticFeedback.mediumImpact();
      if (undo != null) {
        showUndoSnackBar(
          messenger,
          message: l.reminderMarkedDone,
          undoLabel: l.actionUndo,
          onUndo: () => repository.undoDone(undo),
        );
      }
      if (mounted) context.pop();
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final f = ref.watch(formattersProvider);
    final colors = context.ds;
    final text = Theme.of(context).textTheme;
    final reminder = _reminder;
    final distanceUnit = l.distanceShort(f.distanceUnit);

    final children = <Widget>[];
    if (reminder != null) {
      final next = ReminderRules.nextDue(
        reminder.info,
        doneDay: ReminderRules.day(at),
        doneOdometerM: metresFrom(_DoneField.odometer, f),
      );
      final nextParts = [
        if (next.dueDate case final d?) f.fullDate(d),
        if (next.dueOdometerM case final m?)
          l.dueAtOdometer(f.distance(m, unitLabel: distanceUnit)),
      ];
      children.addAll([
        const SizedBox(height: DsSpacing.xs),
        Text(l.reminderTitle(reminder.info), style: text.titleLarge),
        const SizedBox(height: DsSpacing.md),
        dateField(f, l.fieldDoneOn),
        const SizedBox(height: DsSpacing.sm),
        numberField(
          _DoneField.odometer,
          l.fieldDoneOdometer,
          f,
          suffix: distanceUnit,
        ),
        const SizedBox(height: DsSpacing.md),
        Container(
          padding: const EdgeInsets.all(DsSpacing.md),
          decoration: BoxDecoration(
            color: colors.brand.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(DsRadii.card - 4),
          ),
          child: Row(
            children: [
              Icon(Icons.event_repeat_rounded, color: colors.brand),
              const SizedBox(width: DsSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l.nextDueTitle,
                      style: text.labelMedium?.copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                    Text(
                      next.isNothing ? l.nextDueNothing : nextParts.join(' · '),
                      style: text.titleSmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ]);
    }

    return LogFormScaffold(
      title: l.actionMarkDone,
      onSave: reminder == null || saving ? null : () => _save(reminder),
      keypad: keypad(f),
      children: children,
    );
  }
}

/// Picks the date for a reminder saved without one, and saves it.
Future<void> setReminderDate(
  BuildContext context,
  WidgetRef ref,
  ReminderView view,
) async {
  final now = ref.read(clockProvider)();
  final picked = await showDatePicker(
    context: context,
    initialDate: now,
    firstDate: DateTime(now.year - 5),
    lastDate: DateTime(now.year + 10, 12, 31),
    currentDate: now,
  );
  if (picked == null) return;
  await ref.read(reminderRepositoryProvider).setDueDate(view.row.id, picked);
}
