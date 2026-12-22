import 'package:material_ui/material_ui.dart';

import '../../core/format/app_formatters.dart';
import '../../core/l10n/labels.dart';
import '../../core/theme/ds_colors.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/pill_button.dart';
import '../../data/backup/backup_format.dart';
import '../../l10n/gen/app_localizations.dart';

extension BackupProblemTexts on AppLocalizations {
  /// What went wrong and what the driver can do about it. Every problem has
  /// its own text.
  String backupProblem(BackupProblem problem, AppFormatters f) {
    // The name is the same on every phone, always with Western digits.
    final name = f.ltr(backupFileName(DateTime(2026, 12, 31)));
    return switch (problem) {
      BackupProblem.unreadable => problemUnreadable,
      BackupProblem.notZip => problemNotZip(name),
      BackupProblem.cutOff => problemCutOff,
      BackupProblem.notBackup => problemNotBackup(name),
      BackupProblem.newerVersion => problemNewerVersion,
      BackupProblem.tooLarge => problemTooLarge,
      BackupProblem.unexpectedFiles => problemUnexpectedFiles,
      BackupProblem.checksum => problemChecksum,
      BackupProblem.damagedRecords => problemDamagedRecords,
      BackupProblem.noSpace => problemNoSpace,
      BackupProblem.failed => problemFailed,
    };
  }
}

/// The card every backup sheet draws; sheets are see-through by theme.
class BackupSheetCard extends StatelessWidget {
  const BackupSheetCard({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(DsSpacing.sm),
        child: Material(
          color: context.ds.surfaceSolid,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(DsRadii.sheet),
          ),
          clipBehavior: Clip.antiAlias,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(DsSpacing.lg),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: children,
            ),
          ),
        ),
      ),
    );
  }
}

/// Says what went wrong and that the driver's records are unchanged.
class BackupProblemCard extends StatelessWidget {
  const BackupProblemCard({
    super.key,
    required this.title,
    required this.message,
    required this.reassurance,
    this.onChooseAnother,
  });

  final String title;
  final String message;
  final String reassurance;
  final VoidCallback? onChooseAnother;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final colors = context.ds;
    final text = Theme.of(context).textTheme;
    return BackupSheetCard(
      children: [
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: Icon(
            Icons.error_outline_rounded,
            size: 32,
            color: colors.overdue,
          ),
        ),
        const SizedBox(height: DsSpacing.sm),
        Text(title, style: text.titleLarge),
        const SizedBox(height: DsSpacing.xs),
        Text(message, style: text.bodyLarge),
        const SizedBox(height: DsSpacing.xs),
        Text(
          reassurance,
          style: text.bodyMedium?.copyWith(color: colors.textSecondary),
        ),
        const SizedBox(height: DsSpacing.lg),
        if (onChooseAnother != null) ...[
          PillButton(
            label: l.actionChooseAnother,
            icon: Icons.folder_open_rounded,
            onPressed: onChooseAnother,
            expand: true,
          ),
          const SizedBox(height: DsSpacing.xs),
        ],
        PillButton(
          label: l.actionClose,
          variant: PillButtonVariant.outlined,
          onPressed: () => Navigator.of(context).pop(),
          expand: true,
        ),
      ],
    );
  }
}

/// [BackupProblemCard] as a sheet of its own.
Future<void> showBackupProblem(
  BuildContext context, {
  required String title,
  required String message,
  required String reassurance,
}) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  builder: (_) => BackupProblemCard(
    title: title,
    message: message,
    reassurance: reassurance,
  ),
);
