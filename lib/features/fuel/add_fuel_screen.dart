import 'package:flutter/rendering.dart' show OverflowBoxFit;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/l10n/labels.dart';
import '../../core/theme/ds_colors.dart';
import '../../core/theme/tokens.dart';
import '../../core/theme/typography.dart';
import '../../core/widgets/ds_card.dart';
import '../../core/widgets/numeric_keypad.dart';
import '../../core/widgets/pill_button.dart';
import '../../data/db/app_database.dart';
import '../../data/repositories/fuel_log_repository.dart';
import '../../domain/country/country_profile.dart';
import '../../domain/enums.dart';
import '../../domain/units.dart';
import 'fuel_entry.dart';

/// Log a fill-up in a few taps: type what you paid, the rest is worked out.
class AddFuelScreen extends ConsumerStatefulWidget {
  const AddFuelScreen({super.key});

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
  bool _saving = false;
  bool _pricePrefilled = false;

  @override
  void initState() {
    super.initState();
    _entry.amountDecimals = ref.read(formattersProvider).currency.minorDigits;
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
    final milli = await ref.read(lastFuelPriceProvider(fuel).future);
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

  Future<void> _save(Vehicle vehicle, FuelType fuel) async {
    final l = context.l10n;
    final f = ref.read(formattersProvider);
    final messenger = ScaffoldMessenger.of(context);

    void tell(String message) => messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));

    final amount = _entry.value(FuelField.amount);
    final price = _entry.value(FuelField.price);
    final quantity = _entry.value(FuelField.quantity);
    if (amount <= 0) {
      _focus(FuelField.amount);
      tell(l.amountRequired);
      return;
    }
    if (price <= 0 && quantity <= 0) {
      _focus(FuelField.price);
      tell(l.quantityRequired);
      return;
    }

    final odometer = _entry.value(FuelField.odometer);
    final odometerM = odometer > 0
        ? (UnitConversions.displayToKm(odometer, f.distanceUnit) * 1000).round()
        : vehicle.odometerM;

    setState(() => _saving = true);
    try {
      await ref
          .read(fuelLogRepositoryProvider)
          .add(
            FuelLogInput(
              vehicleId: vehicle.id,
              filledAt: ref.read(clockProvider)(),
              odometerM: odometerM,
              fuelType: fuel,
              quantityMilli: (quantity * 1000).round(),
              unitPriceMilli: (price * 1000).round(),
              totalMinor: f.currency.toMinor(amount),
              currency: f.currency.code,
              isFullTank: _fullTank,
            ),
          );
      ref.invalidate(lastFuelPriceProvider(fuel));
      HapticFeedback.mediumImpact();
      tell(l.fuelSaved);
      if (mounted) context.pop();
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final f = ref.watch(formattersProvider);
    final vehicle = switch (ref.watch(activeVehicleProvider)) {
      AsyncData(:final value) => value,
      _ => null,
    };
    final prefs = switch (ref.watch(preferencesProvider)) {
      AsyncData(:final value) => value,
      _ => null,
    };
    final country =
        CountryProfile.byCode(prefs?.countryCode) ?? CountryProfile.fallback;
    final fuels = (vehicle?.type ?? VehicleType.car).fuelsFrom(
      country.fuelTypes,
    );

    if (_fuel == null && vehicle != null) {
      _fuel = fuels.contains(vehicle.primaryFuel)
          ? vehicle.primaryFuel
          : fuels.first;
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _prefillPrice(_fuel!),
      );
    }
    final fuel = _fuel ?? fuels.first;
    final unit = l.energyUnit(fuel.unit);

    Widget field(
      FuelField which,
      String label, {
      String? prefix,
      String? suffix,
      bool large = false,
    }) {
      return FuelEntryTile(
        key: _fieldKeys[which],
        label: label,
        value: _entry.display(which, f),
        prefix: prefix,
        suffix: suffix,
        large: large,
        focused: _focused == which,
        calculatedLabel: _entry.isDerived(which) ? l.calculatedLabel : null,
        placeholder: f.digits('0'),
        onTap: () {
          HapticFeedback.selectionClick();
          _focus(which);
        },
      );
    }

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: l.actionClose,
          icon: const Icon(Icons.close_rounded),
          onPressed: () => context.pop(),
        ),
        title: Text(l.addFuelTitle),
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  DsSpacing.page,
                  0,
                  DsSpacing.page,
                  DsSpacing.md,
                ),
                children: [
                  if (fuels.length > 1) ...[
                    // One row that scrolls sideways if needed: a second row of
                    // chips pushes Full tank under the keypad on short phones.
                    // Runs to the screen edges so a chip that does not fit is
                    // cut by the screen, not by the page margin.
                    OverflowBox(
                      maxWidth: MediaQuery.sizeOf(context).width,
                      fit: OverflowBoxFit.deferToChild,
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(
                          horizontal: DsSpacing.page,
                        ),
                        child: Row(
                          children: [
                            for (final option in fuels) ...[
                              if (option != fuels.first)
                                const SizedBox(width: DsSpacing.xs),
                              ChoiceChip(
                                label: Text(l.fuel(option)),
                                selected: option == fuel,
                                showCheckmark: false,
                                onSelected: (_) => _selectFuel(option),
                              ),
                            ],
                          ],
                        ),
                      ),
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
                    child: SwitchListTile(
                      value: _fullTank,
                      onChanged: (value) => setState(() => _fullTank = value),
                      title: Text(l.fullTankTitle),
                      subtitle: Text(l.fullTankBody),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(DsRadii.card),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Container(
              color: context.ds.surfaceMuted,
              padding: const EdgeInsets.fromLTRB(
                DsSpacing.sm,
                DsSpacing.xs,
                DsSpacing.sm,
                DsSpacing.sm,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  NumericKeypad(
                    onKey: _onKey,
                    onClear: () => setState(() => _entry.clear(_focused)),
                    digitStyle: f.digitStyle,
                    allowDecimal: _focused != FuelField.odometer,
                    // Shorter keys on short phones so the form above keeps
                    // room: 832 dp tall (Galaxy A17) and 640 dp (5.5-inch).
                    keyHeight: switch (MediaQuery.sizeOf(context).height) {
                      < 700 => 40,
                      < 860 => 46,
                      _ => 52,
                    },
                  ),
                  const SizedBox(height: DsSpacing.xs),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: DsSpacing.xxs,
                    ),
                    child: PillButton(
                      label: l.actionSave,
                      icon: Icons.check_rounded,
                      expand: true,
                      onPressed: vehicle == null || _saving
                          ? null
                          : () => _save(vehicle, fuel),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// One tappable number field; the keypad types into whichever is focused.
class FuelEntryTile extends StatelessWidget {
  const FuelEntryTile({
    super.key,
    required this.label,
    required this.value,
    required this.focused,
    required this.onTap,
    this.prefix,
    this.suffix,
    this.large = false,
    this.calculatedLabel,
    this.placeholder = '0',
  });

  final String label;
  final String placeholder;
  final String value;
  final bool focused;
  final VoidCallback onTap;

  /// Currency symbol, always shown left of the number ("Rs 5,000").
  final String? prefix;

  /// Unit, shown after the number in reading order ("18.32 L").
  final String? suffix;
  final bool large;
  final String? calculatedLabel;

  @override
  Widget build(BuildContext context) {
    final colors = context.ds;
    final text = Theme.of(context).textTheme;
    final valueStyle =
        figureStyle(
          large ? text.headlineLarge! : text.titleLarge!,
          weight: large ? FontWeight.w700 : FontWeight.w600,
        ).copyWith(
          color: value.isEmpty ? colors.textSecondary : colors.textPrimary,
        );

    final unitStyle = text.titleSmall?.copyWith(color: colors.textSecondary);

    return Semantics(
      textField: true,
      focused: focused,
      label: label,
      value: value,
      child: Material(
        color: colors.surfaceSolid,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(DsRadii.card - 4),
          side: BorderSide(
            color: focused ? colors.brand : colors.outline,
            width: focused ? 2 : 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: DsSpacing.md,
              vertical: large ? DsSpacing.md : DsSpacing.sm,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: text.labelMedium?.copyWith(
                          color: colors.textSecondary,
                        ),
                      ),
                    ),
                    if (calculatedLabel != null && value.isNotEmpty)
                      Text(
                        calculatedLabel!,
                        style: text.labelSmall?.copyWith(color: colors.brand),
                      ),
                  ],
                ),
                const SizedBox(height: DsSpacing.xxs),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    // Numbers read left to right in every language.
                    Flexible(
                      child: Directionality(
                        textDirection: TextDirection.ltr,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            if (prefix != null) ...[
                              Text(prefix!, style: unitStyle),
                              const SizedBox(width: DsSpacing.xxs + 2),
                            ],
                            Flexible(
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  value.isEmpty ? placeholder : value,
                                  style: valueStyle,
                                  softWrap: false,
                                ),
                              ),
                            ),
                            if (focused)
                              _Caret(
                                height: large ? 30 : 22,
                                color: colors.brand,
                              ),
                          ],
                        ),
                      ),
                    ),
                    if (suffix != null) ...[
                      const SizedBox(width: DsSpacing.xxs + 2),
                      Text(suffix!, style: unitStyle),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Caret extends StatefulWidget {
  const _Caret({required this.height, required this.color});

  final double height;
  final Color color;

  @override
  State<_Caret> createState() => _CaretState();
}

class _CaretState extends State<_Caret> with SingleTickerProviderStateMixin {
  late final AnimationController _blink = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1000),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _blink.stop();
      _blink.value = 1;
    } else if (!_blink.isAnimating) {
      _blink.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _blink.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _blink,
      child: Container(
        margin: const EdgeInsetsDirectional.only(start: 2),
        width: 2,
        height: widget.height,
        color: widget.color,
      ),
    );
  }
}
