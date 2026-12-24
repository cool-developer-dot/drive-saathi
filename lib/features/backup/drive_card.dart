import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/l10n/labels.dart';
import '../../core/theme/ds_colors.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/ds_card.dart';
import '../../core/widgets/pill_button.dart';
import '../../core/widgets/undo_snack_bar.dart';
import '../../data/backup/backup_format.dart';
import '../../data/drive/drive_backup.dart';
import '../../data/drive/drive_storage.dart';
import '../../data/statistics/usage_statistics.dart';
import '../../l10n/gen/app_localizations.dart';
import 'backup_problem.dart';

/// Runs [work] behind "Working with Google Drive…". Null when it failed; the
/// driver has then been told why.
Future<T?> runWithDrive<T extends Object>(
  NavigatorState navigator,
  AppLocalizations l,
  Future<T?> Function() work, {
  String? reassurance,
}) async {
  final waiting = DialogRoute<void>(
    context: navigator.context,
    barrierDismissible: false,
    builder: (_) => PopScope(
      canPop: false,
      child: AlertDialog(
        content: Row(
          children: [
            const CircularProgressIndicator(),
            const SizedBox(width: DsSpacing.lg),
            Expanded(child: Text(l.driveWorking)),
          ],
        ),
      ),
    ),
  );
  navigator.push(waiting);
  String? message;
  try {
    return await work();
  } on DriveException catch (error) {
    debugPrint('DriveSaathi Drive: $error');
    message = switch (error.problem) {
      DriveProblem.noInternet => l.problemDriveInternet,
      DriveProblem.notAllowed => l.problemDrivePermission,
      DriveProblem.full => l.problemDriveFull,
      DriveProblem.failed => l.problemDriveFailed,
    };
  } on Object catch (error) {
    final failure = BackupException.from(error);
    debugPrint('DriveSaathi backup: $failure');
    message = failure.problem == BackupProblem.noSpace
        ? l.problemNoSpace
        : l.problemFailed;
  } finally {
    if (waiting.isActive) navigator.removeRoute(waiting);
  }
  if (navigator.mounted) {
    await showBackupProblem(
      navigator.context,
      title: l.driveFailedTitle,
      message: message,
      reassurance: reassurance ?? l.backupUnchanged,
    );
  }
  return null;
}

enum _TurnOff { keep, delete }

/// Automatic backup to the driver's own Google Drive: off until asked for.
class DriveCard extends ConsumerStatefulWidget {
  const DriveCard({super.key});

  @override
  ConsumerState<DriveCard> createState() => _DriveCardState();
}

class _DriveCardState extends ConsumerState<DriveCard> {
  bool _busy = false;

  /// [work] says whether it was finished; the screen then shows [done].
  Future<void> _run(
    Future<bool> Function() work, {
    required String done,
  }) async {
    if (_busy) return;
    setState(() => _busy = true);
    final l = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final finished = await runWithDrive<bool>(
      Navigator.of(context, rootNavigator: true),
      l,
      work,
    );
    if (!mounted) return;
    ref
      ..invalidate(driveStatusProvider)
      ..invalidate(backupStatusProvider);
    setState(() => _busy = false);
    if (finished ?? false) showMessage(messenger, done);
  }

  DriveBackup get _drive => ref.read(driveBackupProvider);

  Future<bool> _backUp() async {
    await _drive.backUp();
    await ref.read(usageStatisticsProvider).count(UsageEvent.backupDone);
    return true;
  }

  /// Google's own screen comes first; the driver may close it.
  Future<bool> _connectAndBackUp() async =>
      await _drive.connect() && await _backUp();

  Future<void> _turnOff() async {
    final l = context.l10n;
    final answer = await showDialog<_TurnOff>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l.driveOffAskTitle),
        content: Text(l.driveOffAskBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(l.actionCancel),
          ),
          TextButton(
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(dialogContext).colorScheme.error,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(_TurnOff.delete),
            child: Text(l.actionDriveOffDelete),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(_TurnOff.keep),
            child: Text(l.actionDriveOffKeep),
          ),
        ],
      ),
    );
    if (answer == null || !mounted) return;
    final delete = answer == _TurnOff.delete;
    await _run(() async {
      await _drive.turnOff(deleteCopies: delete);
      return true;
    }, done: delete ? l.driveCopiesDeleted : l.driveTurnedOff);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final f = ref.watch(formattersProvider);
    final colors = context.ds;
    final text = Theme.of(context).textTheme;
    final status = ref.watch(driveStatusProvider).value ?? DriveStatus.off;
    final quiet = text.bodyMedium?.copyWith(color: colors.textSecondary);
    const gap = SizedBox(height: DsSpacing.sm);

    return DsCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(
                status.isOn
                    ? Icons.cloud_done_rounded
                    : Icons.cloud_upload_rounded,
                color: status.needsPermission
                    ? colors.dueSoon
                    : status.isOn
                    ? colors.done
                    : colors.brand,
              ),
              const SizedBox(width: DsSpacing.sm),
              Expanded(child: Text(l.driveTitle, style: text.titleMedium)),
            ],
          ),
          gap,
          Text(status.isOn ? l.driveOn : l.driveOffBody, style: quiet),
          if (ref.read(driveBackupProvider).isTest) ...[
            const SizedBox(height: DsSpacing.xs),
            Text(l.driveTestNote, style: quiet),
          ],
          if (status.isOn) ...[
            const SizedBox(height: DsSpacing.xs),
            Text(
              status.lastBackup == null
                  ? l.driveNever
                  : l.driveLast(f.dateTime(status.lastBackup!.toLocal())),
              style: text.bodyMedium,
            ),
            if (status.account case final account?)
              Text(l.driveAccount(f.ltr(account)), style: text.bodyMedium),
          ],
          if (status.needsPermission) ...[
            gap,
            Text(
              l.driveNeedsPermission,
              style: text.bodyMedium?.copyWith(color: colors.dueSoon),
            ),
          ],
          const SizedBox(height: DsSpacing.md),
          PillButton(
            label: !status.isOn
                ? l.actionDriveOn
                : status.needsPermission
                ? l.actionAllow
                : l.actionDriveNow,
            icon: Icons.backup_rounded,
            variant: PillButtonVariant.tonal,
            onPressed: _busy
                ? null
                : () => _run(
                    status.isOn && !status.needsPermission
                        ? _backUp
                        : _connectAndBackUp,
                    done: l.driveSaved,
                  ),
            expand: true,
          ),
          if (status.isOn)
            TextButton(
              onPressed: _busy ? null : _turnOff,
              child: Text(l.actionTurnOff),
            ),
        ],
      ),
    );
  }
}
