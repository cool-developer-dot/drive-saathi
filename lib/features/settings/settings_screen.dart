import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/flavor.dart';
import '../../app/providers.dart';
import '../../app/routes.dart';
import '../../core/format/app_formatters.dart';
import '../../core/l10n/labels.dart';
import '../../core/theme/ds_colors.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/ds_card.dart';
import '../../data/alerts/alert_service.dart';
import '../../domain/alert_planner.dart';
import '../../domain/country/country_profile.dart';
import '../../domain/country/currency.dart';
import '../../domain/preferences.dart';
import '../../domain/units.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final language = ref.watch(effectiveLanguageProvider);
    final isDev = ref.watch(appFlavorProvider).isDev;
    final prefs = switch (ref.watch(preferencesProvider)) {
      AsyncData(:final value) => value,
      _ => const AppPreferences(),
    };
    final controller = ref.read(preferencesProvider.notifier);
    final country =
        CountryProfile.byCode(prefs.countryCode) ?? CountryProfile.fallback;
    final currency = CurrencyInfo.of(prefs.currencyCode);
    final f = ref.watch(formattersProvider);
    final lastBackup = ref.watch(backupStatusProvider).value?.lastBackup;

    return Scaffold(
      appBar: AppBar(title: Text(l.settingsTitle)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          DsSpacing.page,
          DsSpacing.xs,
          DsSpacing.page,
          DsSpacing.xl,
        ),
        children: [
          _Heading(l.settingsLanguage),
          DsCard(
            padding: const EdgeInsets.symmetric(vertical: DsSpacing.xxs),
            child: Column(
              children: [
                for (final entry in languageNativeNames.entries)
                  ListTile(
                    title: Text(entry.value),
                    trailing: entry.key == language
                        ? Icon(Icons.check_rounded, color: context.ds.brand)
                        : null,
                    onTap: () => controller.change(
                      (p) => p.copyWith(languageCode: entry.key),
                    ),
                  ),
              ],
            ),
          ),
          if (language == 'ar') ...[
            _Heading(l.settingsDigits),
            SegmentedButton<DigitStyle>(
              showSelectedIcon: false,
              segments: [
                ButtonSegment(
                  value: DigitStyle.western,
                  label: Text(l.digitsWestern),
                ),
                ButtonSegment(
                  value: DigitStyle.arabicIndic,
                  label: Text(l.digitsArabicIndic),
                ),
              ],
              selected: {prefs.digitStyle},
              onSelectionChanged: (value) =>
                  controller.change((p) => p.copyWith(digitStyle: value.first)),
            ),
          ],
          _Heading(l.settingsTheme),
          SegmentedButton<ThemeMode>(
            showSelectedIcon: false,
            segments: [
              ButtonSegment(
                value: ThemeMode.system,
                label: Text(l.themeSystem),
              ),
              ButtonSegment(value: ThemeMode.light, label: Text(l.themeLight)),
              ButtonSegment(value: ThemeMode.dark, label: Text(l.themeDark)),
            ],
            selected: {prefs.themeMode},
            onSelectionChanged: (value) =>
                controller.change((p) => p.copyWith(themeMode: value.first)),
          ),
          const SizedBox(height: DsSpacing.md),
          DsCard(
            padding: EdgeInsets.zero,
            child: SwitchListTile(
              value: prefs.reduceTransparency,
              onChanged: (value) => controller.change(
                (p) => p.copyWith(reduceTransparency: value),
              ),
              title: Text(l.settingsReduceTransparency),
              subtitle: Text(l.settingsReduceTransparencyBody),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(DsRadii.card),
              ),
            ),
          ),
          _Heading(l.settingsRegion),
          DsCard(
            padding: const EdgeInsets.symmetric(vertical: DsSpacing.xxs),
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.public_rounded),
                  title: Text(l.fieldCountry),
                  subtitle: Text(l.country(country)),
                ),
                ListTile(
                  leading: const Icon(Icons.payments_rounded),
                  title: Text(l.fieldCurrency),
                  subtitle: Text(f.currencyLabel(currency)),
                ),
                ListTile(
                  leading: const Icon(Icons.straighten_rounded),
                  title: Text(l.fieldDistanceUnit),
                  subtitle: Text(
                    '${prefs.distanceUnit == DistanceUnit.km ? l.unitKilometres : l.unitMiles}'
                    ' · ${AppFormatters.efficiencyLabel(prefs.efficiencyUnit)}',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: DsSpacing.md),
          DsCard(
            padding: EdgeInsets.zero,
            child: ListTile(
              leading: const Icon(Icons.settings_backup_restore_rounded),
              title: Text(l.backupTitle),
              subtitle: Text(
                lastBackup == null
                    ? l.backupNever
                    : l.backupLast(f.fullDate(lastBackup.toLocal())),
              ),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => context.push(AppRoutes.backup),
            ),
          ),
          const SizedBox(height: DsSpacing.md),
          DsCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                // Without this, screen readers see the whole card as this row.
                MergeSemantics(
                  child: ListTile(
                    leading: const Icon(Icons.feedback_rounded),
                    title: Text(l.feedbackTitle),
                    subtitle: Text(l.feedbackBody),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => context.push(AppRoutes.feedback),
                  ),
                ),
                SwitchListTile(
                  secondary: const Icon(Icons.bug_report_rounded),
                  // Off until the stored choice is known.
                  value: ref.watch(crashReportsOnProvider).value ?? false,
                  onChanged: ref.read(crashReportsOnProvider.notifier).change,
                  title: Text(l.settingsCrashReports),
                  subtitle: Text(l.settingsCrashReportsBody),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(DsRadii.card),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: DsSpacing.md),
          DsCard(
            padding: EdgeInsets.zero,
            child: ListTile(
              leading: const Icon(Icons.info_rounded),
              title: Text(l.aboutTitle),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => context.push(AppRoutes.about),
            ),
          ),
          if (includesDevTools && isDev) ...[
            const SizedBox(height: DsSpacing.md),
            DsCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.widgets_rounded),
                    title: Text(l.settingsGallery),
                    subtitle: Text(l.settingsGalleryBody),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => context.push(AppRoutes.gallery),
                  ),
                  ListTile(
                    leading: const Icon(Icons.running_with_errors_rounded),
                    title: Text(l.devTestError),
                    subtitle: Text(l.settingsGalleryBody),
                    // A real database error that repeats a number plate, to
                    // see on a phone that the report leaves it out.
                    onTap: () => ref
                        .read(appDatabaseProvider)
                        .customStatement(
                          "INSERT INTO vehicles (id) VALUES ('LEA-1234')",
                        ),
                  ),
                  const _DevAlertTools(),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        DsSpacing.xxs,
        DsSpacing.lg,
        DsSpacing.xxs,
        DsSpacing.xs,
      ),
      child: Text(
        text,
        style: Theme.of(context).textTheme.labelLarge
            ?.copyWith(color: context.ds.textSecondary),
      ),
    );
  }
}

/// Dev builds only: check alerts on a phone without waiting for 9:00.
class _DevAlertTools extends ConsumerWidget {
  const _DevAlertTools();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final f = ref.watch(formattersProvider);
    final time = ref.watch(devAlertTimeProvider).value ?? AlertTime.standard;
    return Column(
      children: [
        ListTile(
          leading: const Icon(Icons.notifications_active_rounded),
          title: Text(l.devRunReminderCheck),
          onTap: () async {
            final messenger = ScaffoldMessenger.of(context);
            final run = await ref
                .read(alertServiceProvider)
                .run(devPreviews: true);
            messenger
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(
                  content: Text(f.digits(l.devReminderCheckDone(run.shown))),
                ),
              );
          },
        ),
        ListTile(
          leading: const Icon(Icons.schedule_rounded),
          title: Text(l.devAlertTime),
          subtitle: Text(f.digits(time.toString())),
          onTap: () async {
            final picked = await showTimePicker(
              context: context,
              initialTime: TimeOfDay(hour: time.hour, minute: time.minute),
            );
            if (picked == null) return;
            final value = AlertTime(picked.hour, picked.minute).toString();
            await ref.read(settingsStoreProvider).writeAll({
              AlertKeys.devAlertTime: value,
            });
            ref.invalidate(devAlertTimeProvider);
            await ref.read(alertServiceProvider).run();
          },
        ),
      ],
    );
  }
}
