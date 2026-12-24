import 'dart:io';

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
import '../../data/backup/backup_service.dart';
import '../../data/statistics/usage_statistics.dart';
import 'backup_problem.dart';
import 'drive_card.dart';
import 'restore_flow.dart';

/// Settings > Backup and restore.
class BackupScreen extends ConsumerStatefulWidget {
  const BackupScreen({super.key});

  @override
  ConsumerState<BackupScreen> createState() => _BackupScreenState();
}

class _BackupScreenState extends ConsumerState<BackupScreen> {
  bool _busy = false;

  /// Makes a backup and hands it to [deliver], which says whether it left
  /// the app. Only then does "Last backup" change.
  Future<void> _backUp(
    Future<bool> Function(String path) deliver, {
    required String doneMessage,
  }) async {
    if (_busy) return;
    setState(() => _busy = true);
    final l = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final service = ref.read(backupServiceProvider);
    File? file;
    try {
      file = await service.create();
      if (await deliver(file.path)) {
        await service.markBackedUp();
        ref.read(usageStatisticsProvider).count(UsageEvent.backupDone);
        ref.invalidate(backupStatusProvider);
        showMessage(messenger, doneMessage);
      }
    } on Object catch (error) {
      final failure = BackupException.from(error);
      debugPrint('DriveSaathi backup: $failure');
      if (!mounted) return;
      await showBackupProblem(
        context,
        title: l.backupFailedTitle,
        message: failure.problem == BackupProblem.noSpace
            ? l.problemNoSpace
            : l.problemFailed,
        reassurance: l.backupUnchanged,
      );
    } finally {
      if (file != null && file.existsSync()) file.deleteSync();
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _askUndo() async {
    final l = context.l10n;
    final flow = ref.read(restoreFlowProvider);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l.undoRestoreAskTitle),
        content: Text(l.undoRestoreAskBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l.actionCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l.actionUndoRestore),
          ),
        ],
      ),
    );
    if (confirmed == true) await flow.undo();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final f = ref.watch(formattersProvider);
    final colors = context.ds;
    final text = Theme.of(context).textTheme;
    final platform = ref.read(backupPlatformProvider);
    final status = ref.watch(backupStatusProvider).value;
    final last = status?.lastBackup;
    final undoable = status?.undoable;
    final offersDrive = ref.watch(offersDriveProvider);
    const gap = SizedBox(height: DsSpacing.sm);

    return Scaffold(
      appBar: AppBar(title: Text(l.backupTitle)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          DsSpacing.page,
          DsSpacing.xs,
          DsSpacing.page,
          DsSpacing.xl,
        ),
        children: [
          DsCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      last == null
                          ? Icons.cloud_off_rounded
                          : Icons.check_circle_rounded,
                      color: last == null ? colors.dueSoon : colors.done,
                    ),
                    const SizedBox(width: DsSpacing.sm),
                    Expanded(
                      child: Text(
                        last == null
                            ? l.backupNever
                            : l.backupLast(f.dateTime(last.toLocal())),
                        style: text.titleMedium,
                      ),
                    ),
                  ],
                ),
                gap,
                Text(
                  last == null ? l.backupWhy : l.backupAgain,
                  style: text.bodyMedium?.copyWith(color: colors.textSecondary),
                ),
              ],
            ),
          ),
          const SizedBox(height: DsSpacing.md),
          if (offersDrive) ...[
            const DriveCard(),
            const SizedBox(height: DsSpacing.lg),
          ],
          // Said before sharing, not after: what is in the file.
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.info_outline_rounded,
                size: 20,
                color: colors.textSecondary,
              ),
              const SizedBox(width: DsSpacing.xs),
              Expanded(child: Text(l.backupContents, style: text.bodyMedium)),
            ],
          ),
          const SizedBox(height: DsSpacing.md),
          PillButton(
            label: _busy ? l.backupMaking : l.actionShareBackup,
            icon: Icons.share_rounded,
            onPressed: _busy
                ? null
                : () => _backUp(platform.share, doneMessage: l.backupShared),
            expand: true,
          ),
          gap,
          PillButton(
            label: l.actionSaveBackup,
            icon: Icons.save_alt_rounded,
            variant: PillButtonVariant.tonal,
            onPressed: _busy
                ? null
                : () => _backUp(
                    (path) => platform.save(path, name: path.split('/').last),
                    doneMessage: l.backupSaved,
                  ),
            expand: true,
          ),
          const SizedBox(height: DsSpacing.xl),
          Text(l.restoreHeading, style: text.titleMedium),
          const SizedBox(height: DsSpacing.xs),
          Text(
            l.restoreFileBody,
            style: text.bodyMedium?.copyWith(color: colors.textSecondary),
          ),
          gap,
          PillButton(
            label: l.actionRestoreFile,
            icon: Icons.folder_open_rounded,
            variant: PillButtonVariant.outlined,
            onPressed: _busy ? null : ref.read(restoreFlowProvider).chooseFile,
            expand: true,
          ),
          if (offersDrive) ...[
            const SizedBox(height: DsSpacing.md),
            Text(
              l.restoreDriveBody,
              style: text.bodyMedium?.copyWith(color: colors.textSecondary),
            ),
            gap,
            PillButton(
              label: l.actionRestoreDrive,
              icon: Icons.cloud_download_rounded,
              variant: PillButtonVariant.outlined,
              onPressed: _busy
                  ? null
                  : ref.read(restoreFlowProvider).chooseCopy,
              expand: true,
            ),
          ],
          if (undoable != null) ...[
            const SizedBox(height: DsSpacing.lg),
            DsCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    l.undoRestoreBody(
                      f.dateTime(undoable.at.toLocal()),
                      f.fullDate(
                        undoable.at.toLocal().add(BackupService.undoFor),
                      ),
                    ),
                    style: text.bodyMedium,
                  ),
                  gap,
                  PillButton(
                    label: l.actionUndoRestore,
                    icon: Icons.undo_rounded,
                    variant: PillButtonVariant.outlined,
                    onPressed: _busy ? null : _askUndo,
                    expand: true,
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
