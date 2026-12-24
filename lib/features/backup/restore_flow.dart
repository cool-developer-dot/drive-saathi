import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../app/routes.dart';
import '../../core/widgets/option_sheet.dart';
import '../../core/widgets/undo_snack_bar.dart';
import '../../data/backup/backup_format.dart';
import '../../data/db/tables.dart';
import '../../data/drive/drive_storage.dart';
import '../../l10n/gen/app_localizations.dart';
import 'backup_problem.dart';
import 'drive_card.dart';
import 'restore_sheet.dart';

final restoreFlowProvider = Provider<RestoreFlow>(RestoreFlow.new);

/// Every way to restore ends here: from the Backup screen, from onboarding,
/// and for a file opened from another app. It always shows what is in the
/// file and asks first.
class RestoreFlow {
  RestoreFlow(this._ref);

  final Ref _ref;

  /// The sheet on screen, if any.
  Route<Object?>? _sheet;
  bool _restoring = false;

  NavigatorState? get _navigator =>
      _ref.read(rootNavigatorKeyProvider).currentState;

  AppLocalizations get _l =>
      lookupAppLocalizations(Locale(_ref.read(effectiveLanguageProvider)));

  /// "Restore from a file".
  Future<void> chooseFile() async {
    final platform = _ref.read(backupPlatformProvider);
    if (await platform.picksByHolding() && !await _explainHolding()) return;
    await _show(
      () => platform.pick(
        maxBytes: _ref.read(backupServiceProvider).limits.zipBytes,
      ),
    );
  }

  /// "Restore from Google Drive".
  Future<void> chooseCopy() async {
    final navigator = _navigator;
    if (navigator == null) return;
    final drive = _ref.read(driveBackupProvider);
    final copies = await runWithDrive(
      navigator,
      _l,
      drive.copies,
      reassurance: _l.restoreUnchanged,
    );
    if (copies == null || !navigator.mounted) return;
    if (copies.isEmpty) {
      await showBackupProblem(
        navigator.context,
        title: _l.driveNoCopiesTitle,
        message: _l.driveNoCopies,
        reassurance: _l.restoreUnchanged,
      );
      return;
    }
    var copy = copies.first;
    if (copies.length > 1) {
      final f = _ref.read(formattersProvider);
      final chosen = await showOptionSheet<DriveCopy>(
        navigator.context,
        title: _l.driveCopiesTitle,
        selected: null,
        options: [
          for (final c in copies)
            SheetOption(c, f.dateTime(c.madeAt.toLocal())),
        ],
      );
      if (chosen == null || !navigator.mounted) return;
      copy = chosen;
    }
    final path = await runWithDrive(navigator, _l, () async {
      final folders = await _ref.read(backupPlatformProvider).folders();
      Directory(folders.temporary).createSync(recursive: true);
      final path = '${folders.temporary}/${rowIdGenerator.v4()}.zip';
      await drive.download(
        copy,
        path,
        maxBytes: _ref.read(backupServiceProvider).limits.zipBytes,
      );
      return path;
    }, reassurance: _l.restoreUnchanged);
    if (path != null) await _show(() async => path, copy: copy);
  }

  /// Android 7: how to choose a zip there. False when the driver closed it.
  Future<bool> _explainHolding() async {
    final context = _navigator?.context;
    if (context == null || !context.mounted) return false;
    final go = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(_l.holdFileTitle),
        content: Text(_l.holdFileBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(_l.actionCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(_l.actionContinue),
          ),
        ],
      ),
    );
    return go ?? false;
  }

  /// Shows the file another app opened with this one, if there is one.
  Future<void> showOpened() => _show(
    () => _ref
        .read(backupPlatformProvider)
        .takeOpened(maxBytes: _ref.read(backupServiceProvider).limits.zipBytes),
  );

  /// [copy] says that the file came from Google Drive.
  Future<void> _show(Future<String?> Function() file, {DriveCopy? copy}) async {
    String? path;
    BackupProblem? problem;
    try {
      path = await file();
      if (path == null) return;
    } on Object catch (error) {
      final failure = BackupException.from(error);
      debugPrint('DriveSaathi restore: $failure');
      problem = failure.problem;
    }
    final navigator = _navigator;
    if (navigator == null || _restoring) {
      _delete(path);
      return;
    }
    // The newest file wins over one still waiting for an answer.
    if (_sheet case final old? when old.isActive) navigator.removeRoute(old);

    final context = navigator.context;
    if (!context.mounted) return;
    final result = await showModalBottomSheet<RestoreAnswer>(
      context: context,
      isScrollControlled: true,
      // Closing by dragging would skip the check that a restore is running.
      enableDrag: false,
      builder: (_) => RestoreSheet(
        path: path,
        problem: problem,
        onShown: (route) => _sheet = route,
        onRestoring: (value) => _restoring = value,
      ),
    );
    _delete(path);
    switch (result) {
      case RestoreAnswer.restored:
        if (copy != null) {
          // Whoever kept copies there wants them on the new phone too.
          await _ref.read(driveBackupProvider).turnOnAfterRestore(copy);
        }
        await _refresh();
        if (!context.mounted) return;
        showUndoSnackBar(
          ScaffoldMessenger.of(context),
          message: copy == null ? _l.restoreDone : _l.restoreDoneDrive,
          undoLabel: _l.actionUndo,
          onUndo: undo,
        );
      case RestoreAnswer.chooseAnother:
        await (copy == null ? chooseFile() : chooseCopy());
      case null:
        break;
    }
  }

  /// Puts back what was on the phone before the last restore.
  Future<void> undo() async {
    if (_restoring) return;
    _restoring = true;
    try {
      await _ref.read(backupServiceProvider).undo();
    } on Object catch (error) {
      final failure = BackupException.from(error);
      debugPrint('DriveSaathi undo: $failure');
      final context = _navigator?.context;
      if (context == null || !context.mounted) return;
      await showBackupProblem(
        context,
        title: _l.undoRestoreFailedTitle,
        message: _l.backupProblem(
          failure.problem,
          _ref.read(formattersProvider),
        ),
        reassurance: _l.restoreUnchanged,
      );
      return;
    } finally {
      _restoring = false;
    }
    await _refresh();
    final context = _navigator?.context;
    if (context == null || !context.mounted) return;
    showMessage(ScaffoldMessenger.of(context), _l.undoRestoreDone);
  }

  /// Everything on screen follows the new data: language, currency, units,
  /// theme, every list and total, and the alerts.
  Future<void> _refresh() async {
    await _ref.read(preferencesProvider.notifier).reload();
    _ref
      ..invalidate(suggestedFuelPriceProvider)
      ..invalidate(devAlertTimeProvider)
      ..invalidate(driveStatusProvider)
      ..invalidate(backupStatusProvider);
    // Any form left open was about the replaced data.
    final context = _navigator?.context;
    if (context != null && context.mounted) {
      GoRouter.of(context).go(AppRoutes.home);
    }
    try {
      await _ref.read(alertsPlatformProvider).cancelAll();
      await _ref.read(alertServiceProvider).run();
    } on Object catch (error) {
      // The records are back; alerts are planned again at the next launch.
      debugPrint('DriveSaathi alerts after restore: $error');
    }
  }

  static void _delete(String? path) {
    if (path == null) return;
    try {
      File(path).deleteSync();
    } on FileSystemException {
      // Cleaned up at the next launch.
    }
  }
}

/// Tidies up old backup files at launch, then watches for files opened from
/// other apps. Wraps the whole app, so it also works during onboarding.
class BackupHost extends ConsumerStatefulWidget {
  const BackupHost({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<BackupHost> createState() => _BackupHostState();
}

class _BackupHostState extends ConsumerState<BackupHost> {
  @override
  void initState() {
    super.initState();
    _start();
  }

  Future<void> _start() async {
    try {
      // The first real screen must be up before a sheet can open over it.
      await ref.read(preferencesProvider.future);
    } on Object {
      // Without settings the app starts at onboarding.
    }
    if (!mounted) return;
    await ref.read(backupServiceProvider).clean();
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted) return;
    final flow = ref.read(restoreFlowProvider);
    ref.read(backupPlatformProvider).listen(flow.showOpened);
    await flow.showOpened();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
