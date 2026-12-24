import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../app/routes.dart';
import '../../core/l10n/labels.dart';
import '../../core/theme/ds_colors.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/ds_card.dart';
import '../../data/alerts/alert_service.dart';

/// Keeps the alerts in step with the reminders: plans them on every app
/// launch and after any change to reminders, odometers or language, opens
/// a reminder when its alert is tapped, and asks for permission once
/// after onboarding when suggested reminders were added.
class AlertsHost extends ConsumerStatefulWidget {
  const AlertsHost({super.key, required this.child, this.onStarted});

  final Widget child;

  /// After the permission question, so that nothing else asks at that moment.
  final VoidCallback? onStarted;

  @override
  ConsumerState<AlertsHost> createState() => _AlertsHostState();
}

class _AlertsHostState extends ConsumerState<AlertsHost> {
  late final AppLifecycleListener _lifecycle;
  bool _running = false;
  bool _again = false;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _onResume);
    WidgetsBinding.instance.addPostFrameCallback((_) => _start());
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  Future<void> _start() async {
    final platform = ref.read(alertsPlatformProvider);
    await platform.init(onTap: _open);
    await ref.read(backgroundWorkProvider).start();
    final launchedFor = await platform.launchReminderId();
    if (launchedFor != null) _open(launchedFor);
    await _plan();
    if (mounted) await askForAlertsAfterOnboarding(context, ref);
    if (mounted) widget.onStarted?.call();
  }

  void _onResume() {
    ref.read(alertsEnabledProvider.notifier).refresh();
    _plan();
  }

  void _open(String reminderId) {
    if (!mounted) return;
    GoRouter.of(context).go(AppRoutes.openReminder(reminderId));
  }

  /// Plans again; calls during a run are folded into one more run.
  Future<void> _plan() async {
    if (_running) {
      _again = true;
      return;
    }
    _running = true;
    try {
      do {
        _again = false;
        await ref.read(alertServiceProvider).run();
      } while (_again && mounted);
    } finally {
      _running = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    ref
      ..listen(remindersProvider, (_, _) => _plan())
      ..listen(vehiclesProvider, (_, _) => _plan())
      ..listen(effectiveLanguageProvider, (_, _) => _plan());
    return widget.child;
  }
}

Future<bool> _wasAsked(WidgetRef ref) async =>
    (await ref.read(settingsStoreProvider).readAll())[AlertKeys.asked] ==
    'true';

/// Right after onboarding, when suggested reminders were added: explains
/// in one line why, then shows the system prompt. Asked only once.
Future<void> askForAlertsAfterOnboarding(
  BuildContext context,
  WidgetRef ref,
) async {
  if (await _wasAsked(ref)) return;
  final reminders = await ref.read(reminderRepositoryProvider).all();
  if (reminders.isEmpty || !context.mounted) return;
  await _ask(context, ref);
}

/// When the first reminder is saved, if alerts were not asked for after
/// onboarding.
Future<void> askForAlertsOnFirstReminder(
  BuildContext context,
  WidgetRef ref,
) async {
  if (await _wasAsked(ref) || !context.mounted) return;
  await _ask(context, ref);
}

Future<void> _ask(BuildContext context, WidgetRef ref) async {
  final platform = ref.read(alertsPlatformProvider);
  if (await platform.areEnabled()) {
    await ref.read(settingsStoreProvider).writeAll({AlertKeys.asked: 'true'});
    return;
  }
  if (!context.mounted) return;
  await ref.read(settingsStoreProvider).writeAll({AlertKeys.asked: 'true'});
  if (!context.mounted) return;
  final allow = await showModalBottomSheet<bool>(
    context: context,
    builder: (sheetContext) => const _PermissionSheet(),
  );
  if (allow == true) await platform.requestPermission();
  await ref.read(alertsEnabledProvider.notifier).refresh();
}

class _PermissionSheet extends ConsumerWidget {
  const _PermissionSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final colors = context.ds;
    final text = Theme.of(context).textTheme;
    // Sheets are see-through by theme; each draws its own card.
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(DsSpacing.sm),
        child: Material(
          color: colors.surfaceSolid,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(DsRadii.sheet),
          ),
          clipBehavior: Clip.antiAlias,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              DsSpacing.lg,
              DsSpacing.lg,
              DsSpacing.lg,
              DsSpacing.md,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.notifications_active_rounded,
                  size: 32,
                  color: colors.brand,
                ),
                const SizedBox(height: DsSpacing.sm),
                Text(l.notifAskTitle, style: text.titleLarge),
                const SizedBox(height: DsSpacing.xs),
                Text(
                  ref.watch(formattersProvider).digits(l.notifAskBody),
                  style: text.bodyMedium?.copyWith(color: colors.textSecondary),
                ),
                const SizedBox(height: DsSpacing.lg),
                OverflowBar(
                  alignment: MainAxisAlignment.end,
                  overflowAlignment: OverflowBarAlignment.end,
                  spacing: DsSpacing.xs,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(false),
                      child: Text(l.actionNotNow),
                    ),
                    FilledButton(
                      onPressed: () => Navigator.of(context).pop(true),
                      child: Text(l.actionAllow),
                    ),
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

/// Shown on Reminders while the phone blocks alerts. The list keeps
/// working; the button asks again or opens the app's notification setting.
class AlertsOffBanner extends ConsumerWidget {
  const AlertsOffBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(alertsEnabledProvider).value != false) {
      return const SizedBox.shrink();
    }
    final l = context.l10n;
    final colors = context.ds;
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        DsSpacing.page,
        0,
        DsSpacing.page,
        DsSpacing.sm,
      ),
      child: Container(
        padding: const EdgeInsetsDirectional.fromSTEB(
          DsSpacing.md,
          DsSpacing.sm,
          DsSpacing.xs,
          DsSpacing.sm,
        ),
        decoration: BoxDecoration(
          color: colors.dueSoon.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(DsRadii.card - 4),
        ),
        child: Row(
          children: [
            Icon(Icons.notifications_off_rounded, color: colors.dueSoon),
            const SizedBox(width: DsSpacing.sm),
            Expanded(child: Text(l.notifOffBanner, style: text.bodyMedium)),
            const SizedBox(width: DsSpacing.xs),
            TextButton(
              onPressed: () async {
                final platform = ref.read(alertsPlatformProvider);
                final allowed = await platform.requestPermission();
                if (!allowed) await platform.openSettings();
                await ref.read(alertsEnabledProvider.notifier).refresh();
              },
              child: Text(l.actionTurnOn),
            ),
          ],
        ),
      ),
    );
  }
}

/// Some brands stop apps to save battery, and with them the daily check.
/// Shown once on those phones, with the way to their battery setting.
class BatteryTipCard extends ConsumerWidget {
  const BatteryTipCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!(ref.watch(batteryTipProvider).value ?? false)) {
      return const SizedBox.shrink();
    }
    final l = context.l10n;
    final colors = context.ds;
    final text = Theme.of(context).textTheme;
    final tip = ref.read(batteryTipProvider.notifier);
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        DsSpacing.page,
        DsSpacing.xs,
        DsSpacing.page,
        DsSpacing.xs,
      ),
      child: DsCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.battery_saver_rounded, color: colors.brand),
                const SizedBox(width: DsSpacing.sm),
                Expanded(
                  child: Text(l.batteryTipTitle, style: text.titleSmall),
                ),
              ],
            ),
            const SizedBox(height: DsSpacing.xs),
            Text(
              l.batteryTipBody,
              style: text.bodyMedium?.copyWith(color: colors.textSecondary),
            ),
            const SizedBox(height: DsSpacing.xs),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: OverflowBar(
                spacing: DsSpacing.xs,
                overflowAlignment: OverflowBarAlignment.end,
                children: [
                  TextButton(onPressed: tip.close, child: Text(l.actionClose)),
                  FilledButton.tonal(
                    onPressed: () async {
                      await ref.read(deviceChannelProvider).openAppSettings();
                      await tip.close();
                    },
                    child: Text(l.actionOpenSettings),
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
