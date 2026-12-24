import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../app/routes.dart';
import '../../core/format/app_formatters.dart';
import '../../core/l10n/labels.dart';
import '../../core/theme/ds_colors.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/illustration.dart';
import '../../core/widgets/option_sheet.dart';
import '../../core/widgets/reminder_card.dart';
import '../../core/widgets/undo_snack_bar.dart';
import '../../data/db/app_database.dart';
import '../../domain/reminders.dart';
import '../../domain/remote_values.dart';
import '../../l10n/gen/app_localizations.dart';
import '../ads/ad_banner.dart';
import '../logs/log_form.dart';
import 'alerts_ui.dart';
import 'reminder_form_screen.dart';
import 'reminder_text.dart';

/// Every reminder, most urgent first: overdue, due soon, later, then the
/// ones waiting for a date, done or switched off.
class RemindersScreen extends ConsumerStatefulWidget {
  const RemindersScreen({super.key, this.openId, this.openRequest});

  /// A reminder to open as soon as it is shown, such as from an alert.
  final String? openId;

  /// Tells one request to open [openId] from the next.
  final String? openRequest;

  @override
  ConsumerState<RemindersScreen> createState() => _RemindersScreenState();
}

enum _Action { setDate, done, edit, delete }

class _RemindersScreenState extends ConsumerState<RemindersScreen> {
  String? _vehicleId;
  String? _opened;

  void _openOnce(List<ReminderView> views) {
    final id = widget.openId;
    final request = widget.openRequest ?? id;
    if (id == null || request == _opened) return;
    final view = views.where((v) => v.row.id == id).firstOrNull;
    if (view == null) return;
    _opened = request;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _showActions(view);
    });
  }

  Future<void> _showActions(ReminderView view) async {
    final l = context.l10n;
    final stage = view.status.stage;
    final action = await showOptionSheet<_Action>(
      context,
      title: l.reminderTitle(view.info),
      options: [
        if (stage == ReminderStage.needsDate)
          SheetOption(_Action.setDate, l.actionSetDate),
        if (view.status.isDue) SheetOption(_Action.done, l.actionMarkDone),
        SheetOption(_Action.edit, l.actionEdit),
        SheetOption(_Action.delete, l.actionDelete),
      ],
      selected: null,
    );
    if (action == null || !mounted) return;
    switch (action) {
      case _Action.setDate:
        await setReminderDate(context, ref, view);
      case _Action.done:
        await context.push(
          Uri(
            path: AppRoutes.reminderDone,
            queryParameters: {'id': view.row.id},
          ).toString(),
        );
      case _Action.edit:
        await context.push(AppRoutes.edit(AppRoutes.editReminder, view.row.id));
      case _Action.delete:
        await _delete(view);
    }
  }

  Future<void> _delete(ReminderView view) async {
    final l = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final repository = ref.read(reminderRepositoryProvider);
    HapticFeedback.mediumImpact();
    final deletion = await repository.delete(view.row.id);
    if (deletion == null) return;
    showUndoSnackBar(
      messenger,
      message: l.reminderDeleted,
      undoLabel: l.actionUndo,
      onUndo: () => repository.restore(deletion),
    );
  }

  void _add() {
    context.push(
      Uri(
        path: AppRoutes.addReminder,
        queryParameters: {'vehicle': ?_vehicleId},
      ).toString(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final text = Theme.of(context).textTheme;
    final views = ref.watch(reminderViewsProvider).value;
    final vehicles = ref.watch(vehiclesProvider).value ?? const <Vehicle>[];

    final title = Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(
        DsSpacing.page,
        DsSpacing.md,
        DsSpacing.sm,
        DsSpacing.sm,
      ),
      child: Row(
        children: [
          Expanded(child: Text(l.navReminders, style: text.headlineMedium)),
          if (vehicles.isNotEmpty)
            IconButton.filledTonal(
              tooltip: l.actionAddReminder,
              icon: const Icon(Icons.add_rounded),
              onPressed: _add,
            ),
        ],
      ),
    );

    if (views == null) {
      return SafeArea(bottom: false, child: Column(children: [title]));
    }
    _openOnce(views);

    final vehicleId = vehicles.any((v) => v.id == _vehicleId)
        ? _vehicleId
        : null;
    final shown = [
      for (final v in views)
        if (vehicleId == null || v.vehicle.id == vehicleId) v,
    ];

    final Widget body;
    if (shown.isEmpty) {
      body = EmptyState(
        drawing: Drawing.bell,
        title: l.remindersEmptyTitle,
        body: l.remindersEmptyBody,
        actionLabel: vehicles.isEmpty ? null : l.actionAddReminder,
        onAction: vehicles.isEmpty ? null : _add,
      );
    } else {
      final children = <Widget>[const BatteryTipCard()];
      ReminderStage? section;
      for (final view in shown) {
        if (view.status.stage != section) {
          section = view.status.stage;
          children.add(_SectionLabel(_stageLabel(l, section)));
        }
        children.add(
          ReminderRow(
            view: view,
            showVehicle: vehicles.length > 1 && vehicleId == null,
            onTap: () => _showActions(view),
            onSetDate: () => setReminderDate(context, ref, view),
          ),
        );
      }
      children.add(const AdBanner(place: AdPlace.reminders));
      body = ListView(
        padding: const EdgeInsets.only(bottom: DsSpacing.navClearance),
        children: children,
      );
    }

    return SafeArea(
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          title,
          const AlertsOffBanner(),
          if (vehicles.length > 1) ...[
            ChipStrip<String?>(
              options: [null, for (final v in vehicles) v.id],
              selected: vehicleId,
              label: (id) => id == null
                  ? l.allVehicles
                  : vehicles.firstWhere((v) => v.id == id).name,
              onSelected: (id) => setState(() => _vehicleId = id),
            ),
            const SizedBox(height: DsSpacing.xs),
          ],
          Expanded(child: body),
        ],
      ),
    );
  }
}

String _stageLabel(AppLocalizations l, ReminderStage stage) => switch (stage) {
  ReminderStage.overdue => l.dueOverdue,
  ReminderStage.dueSoon => l.stageDueSoon,
  ReminderStage.later => l.stageLater,
  ReminderStage.needsDate => l.stageNeedsDate,
  ReminderStage.done => l.stageDone,
  ReminderStage.off => l.stageOff,
};

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(
      DsSpacing.page,
      DsSpacing.md,
      DsSpacing.page,
      DsSpacing.xxs,
    ),
    child: Text(
      text,
      style: Theme.of(context).textTheme.titleSmall
          ?.copyWith(color: context.ds.textSecondary),
    ),
  );
}

/// One reminder: a ring that fills up towards the due point, what it is,
/// and when it is due.
class ReminderRow extends ConsumerWidget {
  const ReminderRow({
    super.key,
    required this.view,
    required this.onTap,
    required this.onSetDate,
    this.showVehicle = false,
  });

  final ReminderView view;
  final VoidCallback onTap;
  final VoidCallback onSetDate;
  final bool showVehicle;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final f = ref.watch(formattersProvider);
    final colors = context.ds;
    final text = Theme.of(context).textTheme;
    final status = view.status;
    final info = view.info;
    final active = status.isDue;
    final color = active
        ? status.dueStatus.color(colors)
        : colors.textSecondary;
    final dueText = active ? l.reminderDueText(status, f) : null;
    // Large text on a small phone must leave room for the title.
    final endWidth = MediaQuery.sizeOf(context).width * 0.36;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: DsSpacing.page,
          vertical: DsSpacing.sm,
        ),
        child: Row(
          children: [
            ProgressRing(
              progress: active ? status.progress : 0,
              color: color,
              child: Icon(reminderIcon(info.kind), size: 20, color: color),
            ),
            const SizedBox(width: DsSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l.reminderTitle(info),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: text.titleSmall,
                  ),
                  Text(
                    _details(l, f, info, status, ref.watch(clockProvider)()),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: text.bodySmall?.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            if (status.stage == ReminderStage.needsDate) ...[
              const SizedBox(width: DsSpacing.xs),
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: endWidth),
                child: TextButton(
                  onPressed: onSetDate,
                  child: Text(l.actionSetDate, textAlign: TextAlign.center),
                ),
              ),
            ] else if (dueText != null) ...[
              const SizedBox(width: DsSpacing.sm),
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: endWidth),
                child: Text(
                  dueText,
                  textAlign: TextAlign.end,
                  style: text.titleSmall?.copyWith(
                    color: status.stage == ReminderStage.later
                        ? colors.textPrimary
                        : color,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _details(
    AppLocalizations l,
    AppFormatters f,
    ReminderInfo info,
    ReminderStatus status,
    DateTime now,
  ) {
    final unit = l.distanceShort(f.distanceUnit);
    String day(DateTime d) =>
        d.year == now.year ? f.dayMonth(d) : f.fullDate(d);
    final parts = <String>[
      if (status.stage == ReminderStage.needsDate)
        l.reminderNeedsDateHint
      else if (status.stage == ReminderStage.done && info.lastDoneAt != null)
        l.doneOnDate(day(info.lastDoneAt!))
      else ...[
        if (info.dueDate case final d?) l.dueOnDate(day(d)),
        if (info.dueOdometerM case final m?)
          l.dueAtOdometer(f.distance(m, unitLabel: unit)),
      ],
      if (info.repeatDistanceM case final every?)
        l.everyDistance(f.distance(every, unitLabel: unit))
      else if (info.repeatDays case final days?)
        repeatDaysLabel(l, f, days),
    ].map(f.digits);
    // The name is the driver's own text: its digits stay as typed, and it
    // keeps its own direction inside Urdu or Arabic.
    return [
      if (showVehicle) '\u2068${view.vehicle.name}\u2069',
      ...parts,
    ].join(' · ');
  }
}
