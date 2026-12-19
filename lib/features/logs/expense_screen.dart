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
import '../../data/repositories/expense_repository.dart';
import '../../domain/country/country_profile.dart';
import '../../domain/country/currency.dart';
import '../../domain/enums.dart';
import 'keypad_form_state.dart';
import 'log_form.dart';
import 'number_input.dart';
import 'odometer_check.dart';

enum _Field { amount, odometer }

/// Log a cost that is not fuel: tax, a fine, a toll, parking, a repair.
class ExpenseScreen extends ConsumerStatefulWidget {
  const ExpenseScreen({super.key, this.editId});

  final String? editId;

  @override
  ConsumerState<ExpenseScreen> createState() => _ExpenseScreenState();
}

class _ExpenseScreenState extends KeypadFormState<ExpenseScreen, _Field> {
  ExpenseCategory? _category;
  Expense? _editing;

  @override
  String? get editId => widget.editId;

  @override
  bool get loaded => _editing != null;

  @override
  _Field get initialField => _Field.amount;

  @override
  Map<_Field, NumberInput> createInputs() => {
    _Field.amount: NumberInput(
      decimals: ref.read(formattersProvider).currency.minorDigits,
    ),
    _Field.odometer: NumberInput(maxIntegerDigits: 9),
  };

  @override
  void initState() {
    super.initState();
    if (isEdit) _load(widget.editId!);
  }

  Future<void> _load(String id) async {
    final expense = await ref.read(expenseRepositoryProvider).findById(id);
    final vehicle = expense == null
        ? null
        : await ref.read(vehicleRepositoryProvider).findById(expense.vehicleId);
    if (!mounted) return;
    if (expense == null || vehicle == null) {
      context.pop();
      return;
    }
    final f = ref.read(formattersProvider);
    final currency = CurrencyInfo.of(expense.currency);
    setState(() {
      _editing = expense;
      editingVehicle = vehicle;
      _category = expense.category;
      at = expense.occurredAt.toLocal();
      inputs[_Field.amount]!
        ..decimals = currency.minorDigits
        ..set(currency.toMajor(expense.amountMinor));
      setDistance(_Field.odometer, expense.odometerM, f);
      note.text = expense.note ?? '';
    });
  }

  Future<void> _save(Vehicle vehicle, ExpenseCategory category) async {
    final l = context.l10n;
    final f = ref.read(formattersProvider);
    final messenger = ScaffoldMessenger.of(context);
    final amount = inputs[_Field.amount]!.value;
    if (amount <= 0) {
      focusField(_Field.amount);
      showMessage(messenger, l.amountRequired);
      return;
    }
    final odometerM = metresFrom(_Field.odometer, f);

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
      final currency = _editing == null
          ? f.currency
          : CurrencyInfo.of(_editing!.currency);
      final input = ExpenseInput(
        vehicleId: vehicle.id,
        occurredAt: at,
        category: category,
        amountMinor: currency.toMinor(amount),
        currency: currency.code,
        odometerM: odometerM,
        note: noteOrNull,
      );
      final repository = ref.read(expenseRepositoryProvider);
      final meterReset = decision == OdometerDecision.meterReset;
      if (isEdit) {
        await repository.update(widget.editId!, input, meterReset: meterReset);
      } else {
        await repository.add(input, meterReset: meterReset);
      }
      HapticFeedback.mediumImpact();
      showMessage(messenger, isEdit ? l.changesSaved : l.expenseSaved);
      if (mounted) context.pop();
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final f = ref.watch(formattersProvider);
    final country = ref.watch(countryProfileProvider);
    final vehicle = this.vehicle();
    final categories = country.expenseCategories;
    final category = _category ?? categories.first;
    final loading = isEdit && !loaded;

    return LogFormScaffold(
      title: isEdit ? l.editExpenseTitle : l.addExpenseTitle,
      hasVehicle: vehicle != null || isEdit,
      onSave: vehicle == null || saving || loading
          ? null
          : () => _save(vehicle, category),
      keypad: keypad(f),
      children: loading
          ? const []
          : [
              numberField(
                _Field.amount,
                l.fieldAmount,
                f,
                prefix: f.currency.symbol,
                large: true,
              ),
              const SizedBox(height: DsSpacing.md),
              FieldLabel(l.fieldCategory),
              Wrap(
                spacing: DsSpacing.xs,
                runSpacing: DsSpacing.xs,
                children: [
                  for (final option in categories)
                    ChoiceChip(
                      label: Text(
                        l.expenseCategory(
                          option,
                          naming: country.expenseNaming,
                        ),
                      ),
                      selected: option == category,
                      showCheckmark: false,
                      onSelected: (_) => setState(() => _category = option),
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
              NoteField(controller: note, focusNode: noteFocus),
            ],
    );
  }
}
