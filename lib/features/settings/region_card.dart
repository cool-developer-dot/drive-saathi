import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/format/app_formatters.dart';
import '../../core/l10n/labels.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/ds_card.dart';
import '../../core/widgets/option_sheet.dart';
import '../../domain/country/country_profile.dart';
import '../../domain/country/currency.dart';
import '../../domain/preferences.dart';
import '../../domain/units.dart';

/// Country, currency and units, each open to change. Nothing that was logged
/// is converted: distances are kept in metres and every cost keeps the
/// currency it was paid in.
class RegionCard extends ConsumerWidget {
  const RegionCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final f = ref.watch(formattersProvider);
    final prefs =
        ref.watch(preferencesProvider).value ?? const AppPreferences();
    final country =
        CountryProfile.byCode(prefs.countryCode) ?? CountryProfile.fallback;
    final costs = ref.watch(numbersProvider).value?.ledger.costs ?? const [];
    final controller = ref.read(preferencesProvider.notifier);
    String distance(DistanceUnit unit) =>
        unit == DistanceUnit.km ? l.unitKilometres : l.unitMiles;

    Future<void> changeCountry() async {
      final code = await showOptionSheet<String>(
        context,
        title: l.fieldCountry,
        selected: country.code,
        options: [
          for (final c in CountryProfile.all) SheetOption(c.code, l.country(c)),
        ],
      );
      final chosen = CountryProfile.byCode(code);
      if (chosen == null || chosen.code == country.code) return;
      await controller.change((p) => p.copyWith(countryCode: chosen.code));
      final same =
          chosen.currencyCode == prefs.currencyCode &&
          chosen.distanceUnit == prefs.distanceUnit &&
          chosen.efficiencyUnit == prefs.efficiencyUnit;
      if (same || !context.mounted) return;
      final follow = await _ask(
        context,
        title: l.followCountryTitle,
        body: l.followCountryBody(
          l.country(chosen),
          [
            f.currencyLabel(CurrencyInfo.of(chosen.currencyCode)),
            distance(chosen.distanceUnit),
            f.ltr(AppFormatters.efficiencyLabel(chosen.efficiencyUnit)),
          ].join(' · '),
        ),
        no: l.actionKeepMine,
        yes: l.actionChange,
      );
      if (!follow) return;
      await controller.change(
        (p) => p.copyWith(
          currencyCode: chosen.currencyCode,
          distanceUnit: chosen.distanceUnit,
          efficiencyUnit: chosen.efficiencyUnit,
        ),
      );
    }

    Future<void> changeCurrency() async {
      final code = await showOptionSheet<String>(
        context,
        title: l.fieldCurrency,
        selected: f.currency.code,
        options: [
          for (final c in CurrencyInfo.all)
            SheetOption(c.code, c.code, subtitle: c.symbol),
        ],
      );
      if (code == null || code == f.currency.code || !context.mounted) return;
      // Someone with costs in the old currency has to know what happens.
      if (costs.any((c) => c.currency != code)) {
        final sure = await _ask(
          context,
          title: l.changeCurrencyTitle(f.ltr(code)),
          body: l.changeCurrencyBody(f.ltr(code)),
          no: l.actionCancel,
          yes: l.actionChange,
        );
        if (!sure) return;
      }
      await controller.change((p) => p.copyWith(currencyCode: code));
    }

    Future<void> changeDistance() async {
      final unit = await showOptionSheet<DistanceUnit>(
        context,
        title: l.fieldDistanceUnit,
        selected: prefs.distanceUnit,
        options: [
          for (final u in DistanceUnit.values) SheetOption(u, distance(u)),
        ],
      );
      if (unit == null || unit == prefs.distanceUnit) return;
      // Miles per gallon does not go with kilometres.
      await controller.change(
        (p) => p.copyWith(
          distanceUnit: unit,
          efficiencyUnit: UnitConversions.efficiencyUnitsFor(unit).first,
        ),
      );
    }

    Future<void> changeEfficiency() async {
      final unit = await showOptionSheet<EfficiencyUnit>(
        context,
        title: l.fieldEfficiencyUnit,
        selected: prefs.efficiencyUnit,
        options: [
          for (final u in UnitConversions.efficiencyUnitsFor(
            prefs.distanceUnit,
          ))
            SheetOption(u, f.ltr(AppFormatters.efficiencyLabel(u))),
        ],
      );
      if (unit == null) return;
      await controller.change((p) => p.copyWith(efficiencyUnit: unit));
    }

    return DsCard(
      padding: const EdgeInsets.symmetric(vertical: DsSpacing.xxs),
      child: Column(
        children: [
          for (final (icon, title, value, onTap) in [
            (
              Icons.public_rounded,
              l.fieldCountry,
              l.country(country),
              changeCountry,
            ),
            (
              Icons.payments_rounded,
              l.fieldCurrency,
              f.currencyLabel(f.currency),
              changeCurrency,
            ),
            (
              Icons.straighten_rounded,
              l.fieldDistanceUnit,
              distance(prefs.distanceUnit),
              changeDistance,
            ),
            (
              Icons.local_gas_station_rounded,
              l.fieldEfficiencyUnit,
              f.ltr(AppFormatters.efficiencyLabel(prefs.efficiencyUnit)),
              changeEfficiency,
            ),
          ])
            ListTile(
              leading: Icon(icon),
              title: Text(title),
              subtitle: Text(value),
              trailing: const Icon(Icons.expand_more_rounded),
              onTap: onTap,
            ),
        ],
      ),
    );
  }
}

Future<bool> _ask(
  BuildContext context, {
  required String title,
  required String body,
  required String no,
  required String yes,
}) async {
  final answer = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(title),
      content: Text(body),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: Text(no),
        ),
        FilledButton(
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: Text(yes),
        ),
      ],
    ),
  );
  return answer ?? false;
}
