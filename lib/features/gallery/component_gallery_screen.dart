import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/ds_colors.dart';
import '../../core/theme/tokens.dart';
import '../../core/theme/typography.dart';
import '../../core/widgets/action_tile.dart';
import '../../core/widgets/brand_mark.dart';
import '../../core/widgets/date_tile.dart';
import '../../core/widgets/ds_card.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/glass_surface.dart';
import '../../core/widgets/illustration.dart';
import '../../core/widgets/keypad_field.dart';
import '../../core/widgets/numeric_keypad.dart';
import '../../core/widgets/pill_button.dart';
import '../../core/widgets/reminder_card.dart';
import '../../core/widgets/spending_bar_chart.dart';
import '../../core/widgets/spending_donut.dart';
import '../../core/widgets/stat_chip.dart';
import '../../core/widgets/trend_line_chart.dart';
import '../../core/widgets/undo_snack_bar.dart';
import '../../core/widgets/vehicle_fields.dart';
import '../../core/widgets/vehicle_switcher_pill.dart';
import '../../domain/enums.dart';

/// Developer-only catalogue of every design-system piece, with dark-mode and
/// right-to-left switches. This replaces a separate design file: review the
/// design here, on a real phone.
class ComponentGalleryScreen extends ConsumerStatefulWidget {
  const ComponentGalleryScreen({super.key});

  @override
  ConsumerState<ComponentGalleryScreen> createState() =>
      _ComponentGalleryScreenState();
}

class _ComponentGalleryScreenState
    extends ConsumerState<ComponentGalleryScreen> {
  bool _dark = false;
  bool _rtl = false;
  bool _seeded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_seeded) return;
    _seeded = true;
    _dark = Theme.of(context).brightness == Brightness.dark;
    _rtl = Directionality.of(context) == TextDirection.rtl;
  }

  @override
  Widget build(BuildContext context) {
    final language = ref.watch(effectiveLanguageProvider);
    final theme = buildAppTheme(
      brightness: _dark ? Brightness.dark : Brightness.light,
      languageCode: language,
    );
    return Theme(
      data: theme,
      child: Directionality(
        textDirection: _rtl ? TextDirection.rtl : TextDirection.ltr,
        child: Builder(builder: _buildBody),
      ),
    );
  }

  Widget _buildBody(BuildContext context) {
    final colors = context.ds;
    final text = Theme.of(context).textTheme;
    final f = ref.watch(formattersProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Component gallery'),
        actions: [
          IconButton(
            tooltip: 'Dark mode',
            icon: Icon(
              _dark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
            ),
            onPressed: () => setState(() => _dark = !_dark),
          ),
          TextButton(
            onPressed: () => setState(() => _rtl = !_rtl),
            child: Text(_rtl ? 'RTL' : 'LTR'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(DsSpacing.page),
        children: [
          const _Title('Brand mark'),
          const Align(
            alignment: AlignmentDirectional.centerStart,
            child: BrandMark(),
          ),
          const _Title('Colour roles'),
          Wrap(
            spacing: DsSpacing.xs,
            runSpacing: DsSpacing.xs,
            children: [
              _Swatch('brand', colors.brand),
              _Swatch('background', colors.background),
              _Swatch('surface', colors.surfaceSolid),
              _Swatch('muted', colors.surfaceMuted),
              _Swatch('text', colors.textPrimary),
              _Swatch('text 2', colors.textSecondary),
              _Swatch('due soon', colors.dueSoon),
              _Swatch('overdue', colors.overdue),
              _Swatch('done', colors.done),
            ],
          ),
          const _Title('Type scale'),
          Text('Display small', style: text.displaySmall),
          Text('Headline medium', style: text.headlineMedium),
          Text('Title large', style: text.titleLarge),
          Text(
            'Body large: costs and reminders for every car.',
            style: text.bodyLarge,
          ),
          Text('Label medium', style: text.labelMedium),
          Text(
            f.money(1845000),
            style: figureStyle(text.displaySmall!)
                .copyWith(color: colors.textPrimary),
          ),
          const _Title('Buttons'),
          Wrap(
            spacing: DsSpacing.xs,
            runSpacing: DsSpacing.xs,
            children: [
              PillButton(
                label: 'Save',
                icon: Icons.check_rounded,
                onPressed: () {},
              ),
              PillButton(
                label: 'Tonal',
                variant: PillButtonVariant.tonal,
                onPressed: () {},
              ),
              PillButton(
                label: 'Back',
                variant: PillButtonVariant.outlined,
                onPressed: () {},
              ),
              const PillButton(label: 'Disabled', onPressed: null),
            ],
          ),
          const _Title('Cards and chips'),
          DsCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Card title', style: text.titleMedium),
                const SizedBox(height: DsSpacing.sm),
                Row(
                  children: [
                    Expanded(
                      child: StatChip(
                        icon: Icons.route_rounded,
                        label: 'Cost per km',
                        value: f.moneyMajor(14.2, decimals: 1),
                      ),
                    ),
                    const SizedBox(width: DsSpacing.sm),
                    Expanded(
                      child: StatChip(
                        icon: Icons.local_gas_station_rounded,
                        label: 'Mileage',
                        value: f.efficiency(13.8),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: DsSpacing.sm),
                const Wrap(
                  spacing: DsSpacing.xs,
                  runSpacing: DsSpacing.xs,
                  children: [
                    ChangeBadge(label: '+8% vs last month', isIncrease: true),
                    ChangeBadge(label: '−5% vs last month', isIncrease: false),
                  ],
                ),
              ],
            ),
          ),
          const _Title('Reminder cards'),
          SizedBox(
            height: 146,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: const [
                ReminderCard(
                  title: 'Oil change',
                  dueText: 'In 320 km',
                  progress: 0.94,
                  status: DueStatus.dueSoon,
                  icon: Icons.oil_barrel_rounded,
                ),
                SizedBox(width: DsSpacing.sm),
                ReminderCard(
                  title: 'Token tax',
                  dueText: 'In 12 days',
                  progress: 0.6,
                  status: DueStatus.ok,
                  icon: Icons.receipt_rounded,
                ),
                SizedBox(width: DsSpacing.sm),
                ReminderCard(
                  title: 'Insurance',
                  dueText: 'Overdue',
                  progress: 1,
                  status: DueStatus.overdue,
                  icon: Icons.shield_rounded,
                ),
              ],
            ),
          ),
          const _Title('Glass (max two on screen)'),
          Container(
            padding: const EdgeInsets.all(DsSpacing.md),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(DsRadii.card),
              gradient: LinearGradient(
                colors: [colors.brand, colors.heroGlowStart, colors.dueSoon],
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const VehicleSwitcherPill(
                  name: 'Honda City',
                  plate: 'LEA-1234',
                  type: VehicleType.car,
                ),
                const SizedBox(height: DsSpacing.sm),
                GlassSurface(
                  borderRadius: BorderRadius.circular(DsRadii.sheet),
                  padding: const EdgeInsets.all(DsSpacing.sm),
                  child: QuickLogRow(
                    actions: QuickLogActions(
                      onFuel: () {},
                      onExpense: () {},
                      onService: () {},
                      onOdometer: () {},
                    ),
                  ),
                ),
              ],
            ),
          ),
          const _Title('Spending chart'),
          DsCard(
            child: SpendingBarChart(
              months: _demoMonths(),
              monthLabel: f.shortMonth,
            ),
          ),
          const _Title('Spending donut'),
          DsCard(
            child: SpendingDonut(
              total: f.money(4947500),
              money: f.money,
              percent: (p) => f.digits('$p%'),
              underOnePercent: f.digits('<1%'),
              slices: [
                DonutSlice(
                  label: 'Fuel',
                  amountMinor: 3247500,
                  color: colors.chartFuel,
                ),
                DonutSlice(
                  label: 'Maintenance and repairs',
                  amountMinor: 650000,
                  color: colors.chartMaintenance,
                ),
                DonutSlice(
                  label: 'Insurance and tax',
                  amountMinor: 1050000,
                  color: colors.chartInsuranceTax,
                ),
                DonutSlice(
                  label: 'Tolls, fines and other',
                  amountMinor: 120000,
                  color: colors.chartRest,
                ),
              ],
            ),
          ),
          const _Title('Trend line'),
          DsCard(
            child: TrendLineChart(
              color: colors.chartFuel,
              monthLabel: f.shortMonth,
              axisLabel: (v, d) => f.number(v, decimals: d),
              valueLabel: (v) => '${f.number(v, decimals: 1)} km/L',
              points: [
                for (final (i, v) in const [
                  12.1,
                  12.8,
                  null,
                  13.4,
                  12.6,
                  13.9,
                ].indexed)
                  TrendPoint(DateTime(2026, 7 + i), v),
              ],
            ),
          ),
          const _Title('Keypad'),
          DsCard(
            color: colors.surfaceMuted,
            padding: const EdgeInsets.all(DsSpacing.xs),
            child: NumericKeypad(onKey: (_) {}, digitStyle: f.digitStyle),
          ),
          const _Title('Form fields'),
          KeypadField(
            label: 'Amount paid',
            value: '3,000',
            prefix: 'Rs',
            focused: true,
            large: true,
            onTap: () {},
          ),
          const SizedBox(height: DsSpacing.sm),
          KeypadField(
            label: 'Odometer reading',
            value: '42,600',
            suffix: 'km',
            focused: false,
            calculatedLabel: 'Estimated',
            onTap: () {},
          ),
          const SizedBox(height: DsSpacing.sm),
          DateTile(label: 'Date', value: 'Today', onTap: () {}),
          const _Title('Vehicle type'),
          Row(
            children: [
              for (final (type, label) in [
                (VehicleType.car, 'Car'),
                (VehicleType.bike, 'Bike'),
                (VehicleType.ev, 'EV'),
              ]) ...[
                if (type != VehicleType.car)
                  const SizedBox(width: DsSpacing.sm),
                Expanded(
                  child: VehicleTypeCard(
                    type: type,
                    label: label,
                    selected: type == VehicleType.car,
                    onTap: () {},
                  ),
                ),
              ],
            ],
          ),
          const _Title('Undo message'),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: PillButton(
              label: 'Show',
              onPressed: () => showUndoSnackBar(
                ScaffoldMessenger.of(context),
                message: 'Fill-up deleted',
                undoLabel: 'Undo',
                onUndo: () {},
              ),
            ),
          ),
          const _Title('Drawings'),
          Wrap(
            spacing: DsSpacing.md,
            runSpacing: DsSpacing.md,
            children: [
              for (final drawing in Drawing.values)
                Illustration(drawing, width: 96),
              const Illustration(Drawing.car, width: 96, muted: true),
            ],
          ),
          const _Title('Empty state'),
          DsCard(
            child: EmptyState(
              drawing: Drawing.receipt,
              title: 'Log your first fill-up',
              body: 'Your real mileage appears after two full tanks.',
              actionLabel: 'Add fuel',
              // A no-op so the sample shows the enabled button, as in the app.
              onAction: () {},
            ),
          ),
          const SizedBox(height: DsSpacing.xxl),
        ],
      ),
    );
  }
}

class _Title extends StatelessWidget {
  const _Title(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: DsSpacing.lg, bottom: DsSpacing.sm),
    child: Text(text, style: Theme.of(context).textTheme.titleMedium),
  );
}

class _Swatch extends StatelessWidget {
  const _Swatch(this.name, this.color);

  final String name;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(DsRadii.chip),
            border: Border.all(color: context.ds.outline),
          ),
        ),
        const SizedBox(height: 4),
        Text(name, style: Theme.of(context).textTheme.labelSmall),
      ],
    );
  }
}

/// Six months of made-up spending for the chart demo.
List<MonthSpend> _demoMonths() {
  const fuel = [12100, 13400, 11800, 14200, 13050, 15200];
  const other = [3200, 1100, 6500, 2000, 4030, 3250];
  return [
    for (var i = 0; i < 6; i++)
      MonthSpend(
        month: DateTime(2026, 7 + i),
        fuelMinor: fuel[i] * 100,
        otherMinor: other[i] * 100,
      ),
  ];
}
