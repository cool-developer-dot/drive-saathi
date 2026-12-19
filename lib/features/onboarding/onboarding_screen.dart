import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/format/app_formatters.dart';
import '../../core/l10n/labels.dart';
import '../../core/theme/ds_colors.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/ds_card.dart';
import '../../core/widgets/option_sheet.dart';
import '../../core/widgets/pill_button.dart';
import '../../core/widgets/vehicle_switcher_pill.dart';
import '../../data/repositories/onboarding_service.dart';
import '../../domain/country/country_detector.dart';
import '../../domain/country/country_profile.dart';
import '../../domain/country/currency.dart';
import '../../domain/enums.dart';
import '../../domain/units.dart';

/// Three steps, under a minute: language, region, first vehicle.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  static const _stepCount = 3;

  int _step = 0;
  bool _saving = false;

  /// What the phone told us; null until the hints arrive.
  DetectedRegion? _detected;
  bool _regionTouched = false;

  /// Currency and unit controls stay folded into one line until asked for.
  bool _showUnits = false;

  /// Null until detected with confidence or chosen by the user. Onboarding
  /// cannot finish without it: a wrong silent default would put every amount
  /// in the wrong currency.
  CountryProfile? _country;
  late String _currencyCode;
  late DistanceUnit _distance;
  late EfficiencyUnit _efficiency;

  VehicleType _type = VehicleType.car;
  late FuelType _fuel;
  bool _suggestedReminders = true;
  final _name = TextEditingController();
  final _plate = TextEditingController();
  final _odometer = TextEditingController();

  @override
  void initState() {
    super.initState();
    _applyUnits(CountryProfile.fallback);
    ref.read(regionHintsProvider.future).then((hints) {
      if (!mounted || _regionTouched) return;
      final detected = CountryDetector.detect(hints);
      setState(() {
        _detected = detected;
        if (detected.profile case final profile?) _applyCountry(profile);
      });
    });
  }

  @override
  void dispose() {
    _name.dispose();
    _plate.dispose();
    _odometer.dispose();
    super.dispose();
  }

  void _applyCountry(CountryProfile profile) {
    _country = profile;
    _applyUnits(profile);
  }

  /// Currency, units and fuel follow the country. Before one is known they
  /// hold the fallback's values, which are never saved.
  void _applyUnits(CountryProfile profile) {
    _currencyCode = profile.currencyCode;
    _distance = profile.distanceUnit;
    _efficiency = profile.efficiencyUnit;
    _fuel = _type.fuelsFrom(profile.fuelTypes).first;
  }

  /// The vehicle step lists this country's fuels.
  CountryProfile get _fuelCountry => _country ?? CountryProfile.fallback;

  void _next() {
    if (_step < _stepCount - 1) {
      setState(() => _step++);
    } else {
      _finish();
    }
  }

  void _back() {
    if (_step > 0) setState(() => _step--);
  }

  Future<void> _finish() async {
    if (_saving) return;
    final country = _country;
    if (country == null) {
      // Cannot happen through the UI (Continue is off without a country),
      // but never save a guessed region: send the user back to choose.
      setState(() => _step = 1);
      return;
    }
    setState(() => _saving = true);
    final l = context.l10n;
    final language = ref.read(effectiveLanguageProvider);
    final odometer =
        double.tryParse(AppFormatters.normalizeDigits(_odometer.text)) ?? 0;
    final name = _name.text.trim();
    final plate = _plate.text.trim();

    try {
      final prefs = await ref.read(preferencesProvider.future);
      await ref
          .read(preferencesProvider.notifier)
          .completeOnboarding(
            OnboardingResult(
              preferences: prefs.copyWith(
                languageCode: language,
                countryCode: country.code,
                currencyCode: _currencyCode,
                distanceUnit: _distance,
                efficiencyUnit: _efficiency,
              ),
              vehicleName: name.isEmpty ? l.defaultVehicleName(_type) : name,
              vehicleType: _type,
              fuelType: _fuel,
              plate: plate.isEmpty ? null : plate.toUpperCase(),
              odometerM:
                  (UnitConversions.displayToKm(odometer, _distance) * 1000)
                      .round(),
              annualTax: country.annualTax,
              addSuggestedReminders: _suggestedReminders,
            ),
          );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final isLast = _step == _stepCount - 1;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                DsSpacing.page,
                DsSpacing.md,
                DsSpacing.page,
                0,
              ),
              child: _StepIndicator(step: _step, total: _stepCount),
            ),
            Expanded(
              child: AnimatedSwitcher(
                duration: DsMotion.of(context, DsMotion.normal),
                switchInCurve: DsMotion.standard,
                // Pin steps to the top; the default centres short steps,
                // which makes the heading jump between steps.
                layoutBuilder: (current, previous) => Stack(
                  alignment: AlignmentDirectional.topStart,
                  children: [...previous, ?current],
                ),
                child: KeyedSubtree(
                  key: ValueKey(_step),
                  child: switch (_step) {
                    0 => _LanguageStep(),
                    1 => _buildRegionStep(context),
                    _ => _buildVehicleStep(context),
                  },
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
              child: Row(
                children: [
                  if (_step > 0) ...[
                    PillButton(
                      label: l.actionBack,
                      variant: PillButtonVariant.outlined,
                      onPressed: _saving ? null : _back,
                    ),
                    const SizedBox(width: DsSpacing.sm),
                  ],
                  Expanded(
                    child: PillButton(
                      label: isLast ? l.actionStart : l.actionContinue,
                      icon: isLast ? Icons.check_rounded : null,
                      // Off on the region step until a country is chosen.
                      onPressed: _saving || (_step == 1 && _country == null)
                          ? null
                          : _next,
                      expand: true,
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

  Widget _buildRegionStep(BuildContext context) {
    final l = context.l10n;
    final colors = context.ds;
    final text = Theme.of(context).textTheme;
    final language = ref.watch(effectiveLanguageProvider);
    final f = ref.watch(formattersProvider);
    final detected = _detected;
    final source = detected?.source ?? RegionSource.unknown;
    final country = _country;
    final asking = source == RegionSource.unknown;
    // Time zone, roaming and "unknown" are guesses: make them stand out
    // until the user has picked something themselves.
    final needsCheck = !(detected?.isConfident ?? false) && !_regionTouched;

    // Likely countries as one-tap chips; also listed first in the full list.
    final quickPicks = <CountryProfile>[
      ?detected?.profile,
      ...?detected?.alternatives,
    ];

    void choose(CountryProfile profile) => setState(() {
      _regionTouched = true;
      _applyCountry(profile);
    });

    // One short line under the title; guesses are tinted so they get read.
    // Once the user picks another country, "Detected from your SIM" is no
    // longer true, so the neutral line takes its place.
    final pickedOther =
        _regionTouched &&
        country != null &&
        country.code != detected?.profile?.code;
    final message = pickedOther
        ? l.regionSourceUnknown
        : switch (source) {
            RegionSource.sim => l.regionSourceSim,
            RegionSource.network => l.regionSourceNetwork,
            RegionSource.roaming => l.regionSourceRoaming,
            RegionSource.timeZone => l.regionSourceTimeZone,
            RegionSource.unknown => l.regionSourceUnknown,
          };

    Future<void> pickCountry() async {
      final code = await showOptionSheet<String>(
        context,
        title: l.fieldCountry,
        selected: country?.code,
        options: [
          for (final c in {...quickPicks, ...CountryProfile.all})
            SheetOption(c.code, c.nameFor(language)),
        ],
      );
      if (code != null) choose(CountryProfile.byCode(code)!);
    }

    Future<void> pickCurrency() async {
      final code = await showOptionSheet<String>(
        context,
        title: l.fieldCurrency,
        selected: _currencyCode,
        options: [
          for (final c in CurrencyInfo.all)
            SheetOption(c.code, c.code, subtitle: c.symbol),
        ],
      );
      if (code != null) setState(() => _currencyCode = code);
    }

    final unitsSummary = [
      f.currencyLabel(CurrencyInfo.of(_currencyCode)),
      f.ltr(_distance == DistanceUnit.km ? l.unitKmShort : l.unitMiShort),
      f.ltr(AppFormatters.efficiencyLabel(_efficiency)),
    ].join(' · ');

    return _StepScaffold(
      title: asking ? l.onboardingRegionAskTitle : l.onboardingRegionTitle,
      body: message,
      emphasizeBody: needsCheck,
      children: [
        if (quickPicks.length > 1) ...[
          Wrap(
            spacing: DsSpacing.xs,
            runSpacing: DsSpacing.xs,
            children: [
              for (final c in quickPicks)
                ChoiceChip(
                  label: Text(c.nameFor(language)),
                  selected: c == country,
                  onSelected: (_) => choose(c),
                ),
            ],
          ),
          const SizedBox(height: DsSpacing.md),
        ],
        DsCard(
          padding: const EdgeInsets.symmetric(vertical: DsSpacing.xs),
          child: Column(
            children: [
              _PickerRow(
                label: l.fieldCountry,
                value: country?.nameFor(language) ?? l.countryPlaceholder,
                emphasize: country == null,
                onTap: pickCountry,
              ),
              if (country != null && _showUnits) ...[
                const Divider(indent: DsSpacing.md, endIndent: DsSpacing.md),
                _PickerRow(
                  label: l.fieldCurrency,
                  value: f.currencyLabel(CurrencyInfo.of(_currencyCode)),
                  onTap: pickCurrency,
                ),
              ],
            ],
          ),
        ),
        // Currency and units follow the country and are rarely wrong, so
        // they stay one line until the user asks to change them.
        if (country != null && !_showUnits)
          Padding(
            padding: const EdgeInsetsDirectional.only(start: DsSpacing.md + 4),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    unitsSummary,
                    style: text.bodyMedium?.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () => setState(() => _showUnits = true),
                  child: Text(l.actionChange),
                ),
              ],
            ),
          ),
        if (country != null && _showUnits) ...[
          const SizedBox(height: DsSpacing.lg),
          _FieldLabel(l.fieldDistanceUnit),
          SegmentedButton<DistanceUnit>(
            showSelectedIcon: false,
            segments: [
              ButtonSegment(
                value: DistanceUnit.km,
                label: Text(l.unitKilometres),
              ),
              ButtonSegment(value: DistanceUnit.mi, label: Text(l.unitMiles)),
            ],
            selected: {_distance},
            onSelectionChanged: (value) => setState(() {
              _distance = value.first;
              _efficiency = UnitConversions.efficiencyUnitsFor(_distance).first;
            }),
          ),
          const SizedBox(height: DsSpacing.md),
          _FieldLabel(l.fieldEfficiencyUnit),
          SegmentedButton<EfficiencyUnit>(
            showSelectedIcon: false,
            segments: [
              for (final unit in UnitConversions.efficiencyUnitsFor(_distance))
                ButtonSegment(
                  value: unit,
                  label: Text(AppFormatters.efficiencyLabel(unit)),
                ),
            ],
            selected: {_efficiency},
            onSelectionChanged: (value) =>
                setState(() => _efficiency = value.first),
          ),
        ],
      ],
    );
  }

  Widget _buildVehicleStep(BuildContext context) {
    final l = context.l10n;
    final fuels = _type.fuelsFrom(_fuelCountry.fuelTypes);

    return _StepScaffold(
      title: l.onboardingVehicleTitle,
      body: l.onboardingVehicleBody,
      children: [
        Row(
          children: [
            for (final type in VehicleType.values) ...[
              Expanded(
                child: _TypeCard(
                  type: type,
                  label: l.vehicleType(type),
                  selected: type == _type,
                  onTap: () => setState(() {
                    _type = type;
                    _fuel = type.fuelsFrom(_fuelCountry.fuelTypes).first;
                  }),
                ),
              ),
              if (type != VehicleType.values.last)
                const SizedBox(width: DsSpacing.sm),
            ],
          ],
        ),
        const SizedBox(height: DsSpacing.lg),
        TextField(
          controller: _name,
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
          controller: _plate,
          textInputAction: TextInputAction.next,
          textCapitalization: TextCapitalization.characters,
          decoration: InputDecoration(labelText: l.fieldPlate),
        ),
        const SizedBox(height: DsSpacing.sm),
        TextField(
          controller: _odometer,
          keyboardType: const TextInputType.numberWithOptions(decimal: false),
          inputFormatters: [LengthLimitingTextInputFormatter(9)],
          decoration: InputDecoration(
            labelText: l.fieldOdometer,
            hintText: l.fieldOdometerHint,
            suffixText: l.distanceShort(_distance),
          ),
        ),
        if (fuels.length > 1) ...[
          const SizedBox(height: DsSpacing.lg),
          _FieldLabel(l.fieldFuelType),
          Wrap(
            spacing: DsSpacing.xs,
            runSpacing: DsSpacing.xs,
            children: [
              for (final fuel in fuels)
                ChoiceChip(
                  label: Text(l.fuel(fuel)),
                  selected: fuel == _fuel,
                  onSelected: (_) => setState(() => _fuel = fuel),
                ),
            ],
          ),
        ],
        const SizedBox(height: DsSpacing.md),
        DsCard(
          padding: EdgeInsets.zero,
          child: SwitchListTile(
            value: _suggestedReminders,
            onChanged: (value) => setState(() => _suggestedReminders = value),
            title: Text(l.suggestedRemindersTitle),
            subtitle: Text(l.suggestedRemindersBody),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(DsRadii.card),
            ),
          ),
        ),
      ],
    );
  }
}

class _LanguageStep extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final current = ref.watch(effectiveLanguageProvider);
    return _StepScaffold(
      title: l.onboardingLanguageTitle,
      body: l.onboardingLanguageBody,
      children: [
        for (final entry in languageNativeNames.entries) ...[
          _ChoiceCard(
            label: entry.value,
            selected: entry.key == current,
            onTap: () => ref
                .read(preferencesProvider.notifier)
                .change((p) => p.copyWith(languageCode: entry.key)),
          ),
          const SizedBox(height: DsSpacing.sm),
        ],
      ],
    );
  }
}

class _StepScaffold extends StatelessWidget {
  const _StepScaffold({
    required this.title,
    required this.body,
    required this.children,
    this.emphasizeBody = false,
  });

  final String title;
  final String body;
  final List<Widget> children;

  /// Brand colour for a line the user should not skip, such as a guess.
  final bool emphasizeBody;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        DsSpacing.page,
        DsSpacing.lg,
        DsSpacing.page,
        DsSpacing.lg,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: text.headlineMedium),
          const SizedBox(height: DsSpacing.xs),
          Text(
            body,
            style: text.bodyMedium?.copyWith(
              color: emphasizeBody
                  ? context.ds.brand
                  : context.ds.textSecondary,
            ),
          ),
          const SizedBox(height: DsSpacing.lg),
          ...children,
        ],
      ),
    );
  }
}

class _StepIndicator extends StatelessWidget {
  const _StepIndicator({required this.step, required this.total});

  final int step;
  final int total;

  @override
  Widget build(BuildContext context) {
    final colors = context.ds;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            for (var i = 0; i < total; i++) ...[
              Expanded(
                child: AnimatedContainer(
                  duration: DsMotion.of(context, DsMotion.normal),
                  height: 4,
                  decoration: BoxDecoration(
                    color: i <= step ? colors.brand : colors.outline,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              if (i < total - 1) const SizedBox(width: 6),
            ],
          ],
        ),
        const SizedBox(height: DsSpacing.xs),
        Text(
          context.l10n.stepOf(step + 1, total),
          style: Theme.of(context).textTheme.labelMedium
              ?.copyWith(color: colors.textSecondary),
        ),
      ],
    );
  }
}

class _ChoiceCard extends StatelessWidget {
  const _ChoiceCard({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.ds;
    return Material(
      color: colors.surfaceSolid,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(DsRadii.card),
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
          padding: const EdgeInsets.symmetric(
            horizontal: DsSpacing.lg - 4,
            vertical: DsSpacing.md + 2,
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              AnimatedOpacity(
                opacity: selected ? 1 : 0,
                duration: DsMotion.of(context, DsMotion.fast),
                child: Icon(Icons.check_circle_rounded, color: colors.brand),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TypeCard extends StatelessWidget {
  const _TypeCard({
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

class _PickerRow extends StatelessWidget {
  const _PickerRow({
    required this.label,
    required this.value,
    required this.onTap,
    this.emphasize = false,
  });

  final String label;
  final String value;
  final VoidCallback onTap;

  /// Brand colour for a placeholder the user still has to act on.
  final bool emphasize;

  @override
  Widget build(BuildContext context) {
    final colors = context.ds;
    final text = Theme.of(context).textTheme;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: DsSpacing.md + 4,
          vertical: DsSpacing.sm,
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: text.labelMedium?.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                  Text(
                    value,
                    style: emphasize
                        ? text.bodyLarge?.copyWith(
                            color: colors.brand,
                            fontWeight: FontWeight.w600,
                          )
                        : text.bodyLarge,
                  ),
                ],
              ),
            ),
            Icon(
              Icons.expand_more_rounded,
              color: emphasize ? colors.brand : colors.textSecondary,
            ),
          ],
        ),
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text);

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
