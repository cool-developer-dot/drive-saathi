import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/l10n/labels.dart';
import '../../core/theme/ds_colors.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/pill_button.dart';
import '../../data/backup/backup_database.dart';
import '../../data/backup/backup_format.dart';
import '../../data/backup/backup_service.dart';
import 'backup_problem.dart';

enum RestoreAnswer { restored, chooseAnother }

/// Checks a file, shows what it holds and what it would replace, and
/// restores it only when the driver says so.
class RestoreSheet extends ConsumerStatefulWidget {
  const RestoreSheet({
    super.key,
    this.path,
    this.problem,
    required this.onShown,
    required this.onRestoring,
  });

  /// The app's own copy of the file; null when [problem] says why not.
  final String? path;
  final BackupProblem? problem;

  final ValueChanged<Route<Object?>> onShown;
  final ValueChanged<bool> onRestoring;

  @override
  ConsumerState<RestoreSheet> createState() => _RestoreSheetState();
}

class _RestoreSheetState extends ConsumerState<RestoreSheet> {
  PreparedRestore? _backup;
  BackupSummary? _now;
  BackupProblem? _problem;
  bool _restoring = false;

  @override
  void initState() {
    super.initState();
    _problem = widget.problem;
    if (widget.path case final path?) _check(path);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    widget.onShown(ModalRoute.of(context)!);
  }

  Future<void> _check(String path) async {
    final service = ref.read(backupServiceProvider);
    try {
      final backup = await service.prepare(path);
      final now = await service.current();
      if (!mounted) return;
      setState(() {
        _backup = backup;
        _now = now;
      });
    } on Object catch (error) {
      _fail(error);
    }
  }

  Future<void> _restore() async {
    if (_restoring) return;
    setState(() => _restoring = true);
    widget.onRestoring(true);
    try {
      await ref.read(backupServiceProvider).restore(_backup!);
      if (mounted) Navigator.of(context).pop(RestoreAnswer.restored);
    } on Object catch (error) {
      _fail(error);
    } finally {
      widget.onRestoring(false);
    }
  }

  void _fail(Object error) {
    final failure = BackupException.from(error);
    debugPrint('DriveSaathi restore: $failure');
    if (!mounted) return;
    setState(() {
      _restoring = false;
      _problem = failure.problem;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final f = ref.watch(formattersProvider);
    return PopScope(
      canPop: !_restoring,
      child: switch ((_problem, _backup, _now)) {
        (final problem?, _, _) => BackupProblemCard(
          title: l.restoreFailedTitle,
          message: l.backupProblem(problem, f),
          reassurance: l.restoreUnchanged,
          onChooseAnother: () =>
              Navigator.of(context).pop(RestoreAnswer.chooseAnother),
        ),
        (_, final backup?, final now?) => _preview(context, backup, now),
        _ => BackupSheetCard(children: [_Working(l.restoreChecking)]),
      },
    );
  }

  Widget _preview(
    BuildContext context,
    PreparedRestore backup,
    BackupSummary now,
  ) {
    final l = context.l10n;
    final f = ref.watch(formattersProvider);
    final colors = context.ds;
    final text = Theme.of(context).textTheme;
    final held = backup.summary;
    final comma = f.isRtl ? '، ' : ', ';

    return BackupSheetCard(
      children: [
        Text(l.restoreAskTitle, style: text.titleLarge),
        const SizedBox(height: DsSpacing.md),
        _Fact(l.restoreMadeOn, f.dateTime(backup.createdAt.toLocal())),
        _Fact(
          l.navVehicles,
          held.vehicleNames.isEmpty
              ? f.number(0)
              // Isolated, so an English name keeps its place in Urdu.
              : held.vehicleNames.map((n) => '\u2068$n\u2069').join(comma),
        ),
        _Fact(l.restoreLogs, f.number(held.logCount)),
        _Fact(l.navReminders, f.number(held.reminderCount)),
        const SizedBox(height: DsSpacing.sm),
        Container(
          padding: const EdgeInsets.all(DsSpacing.md),
          decoration: BoxDecoration(
            color: now.isEmpty
                ? colors.surfaceMuted
                : colors.dueSoon.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(DsRadii.field),
          ),
          child: Text(
            now.isEmpty
                ? l.restoreNothingHere
                : f.digits(
                    '${l.restoreReplaces(l.countVehicles(now.vehicleNames.length), l.countLogs(now.logCount))} '
                    '${l.restoreCanUndo}',
                  ),
            style: text.bodyMedium,
          ),
        ),
        const SizedBox(height: DsSpacing.lg),
        if (_restoring)
          _Working(l.restoreWorking)
        else ...[
          PillButton(
            label: l.actionRestore,
            icon: Icons.settings_backup_restore_rounded,
            onPressed: _restore,
            expand: true,
          ),
          const SizedBox(height: DsSpacing.xs),
          PillButton(
            label: l.actionCancel,
            variant: PillButtonVariant.outlined,
            onPressed: () => Navigator.of(context).pop(),
            expand: true,
          ),
        ],
      ],
    );
  }
}

/// "Logs   34": a label and what the file holds.
class _Fact extends StatelessWidget {
  const _Fact(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.only(bottom: DsSpacing.sm),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 2,
              child: Text(
                label,
                style: text.bodyMedium?.copyWith(
                  color: context.ds.textSecondary,
                ),
              ),
            ),
            const SizedBox(width: DsSpacing.sm),
            Expanded(
              flex: 3,
              child: Text(
                value,
                textAlign: TextAlign.end,
                style: text.bodyLarge,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A few words on what the app is busy with, said aloud by screen readers.
class _Working extends StatelessWidget {
  const _Working(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: DsSpacing.sm),
        child: Row(
          children: [
            Icon(Icons.hourglass_top_rounded, color: context.ds.brand),
            const SizedBox(width: DsSpacing.sm),
            Expanded(
              child: Text(label, style: Theme.of(context).textTheme.bodyLarge),
            ),
          ],
        ),
      ),
    );
  }
}
