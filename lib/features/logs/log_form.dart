import 'package:flutter/rendering.dart' show OverflowBoxFit;
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/routes.dart';
import '../../core/format/app_formatters.dart';
import '../../core/l10n/labels.dart';
import '../../core/theme/ds_colors.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/illustration.dart';
import '../../core/widgets/numeric_keypad.dart';
import '../../core/widgets/pill_button.dart';

/// Keys shorter on short phones so the form above keeps room: 832 dp tall
/// (Galaxy A17) and 640 dp (5.5-inch).
double keypadKeyHeight(BuildContext context) =>
    switch (MediaQuery.sizeOf(context).height) {
      < 700 => 40,
      < 860 => 46,
      _ => 52,
    };

/// The layout every log form shares: fields that scroll, and under them
/// the number pad and Save, always in reach of the thumb.
class LogFormScaffold extends StatelessWidget {
  const LogFormScaffold({
    super.key,
    required this.title,
    required this.children,
    required this.onSave,
    this.keypad,
    this.hasVehicle = true,
  });

  final String title;
  final List<Widget> children;

  /// Null while saving or when there is nothing to save.
  final VoidCallback? onSave;

  /// Hidden while a text field has the phone's own keyboard up.
  final NumericKeypad? keypad;

  /// Without a vehicle there is nothing to log against: the form shows a
  /// way to add one instead.
  final bool hasVehicle;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: l.actionClose,
          icon: const Icon(Icons.close_rounded),
          onPressed: () => context.pop(),
        ),
        title: Text(title),
      ),
      body: SafeArea(
        top: false,
        child: !hasVehicle
            ? EmptyState(
                drawing: Drawing.garage,
                title: l.noVehicle,
                body: l.vehiclesEmptyBody,
                actionLabel: l.actionAddVehicle,
                onAction: () => context.pushReplacement(AppRoutes.addVehicle),
              )
            : Column(
                children: [
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(
                        DsSpacing.page,
                        0,
                        DsSpacing.page,
                        DsSpacing.md,
                      ),
                      children: children,
                    ),
                  ),
                  Container(
                    color: context.ds.surfaceMuted,
                    padding: const EdgeInsets.fromLTRB(
                      DsSpacing.sm,
                      DsSpacing.xs,
                      DsSpacing.sm,
                      DsSpacing.sm,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (keypad != null) ...[
                          keypad!,
                          const SizedBox(height: DsSpacing.xs),
                        ],
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: DsSpacing.xxs,
                          ),
                          child: PillButton(
                            label: l.actionSave,
                            icon: Icons.check_rounded,
                            expand: true,
                            onPressed: onSave,
                          ),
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

/// A row of choice chips that scrolls sideways instead of wrapping, so a
/// second row never pushes the form under the keypad. Runs to the screen
/// edges so a chip that does not fit is cut by the screen, not the margin.
class ChipStrip<T> extends StatelessWidget {
  const ChipStrip({
    super.key,
    required this.options,
    required this.selected,
    required this.label,
    required this.onSelected,
  });

  final List<T> options;
  final T? selected;
  final String Function(T) label;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    return OverflowBox(
      minWidth: width,
      maxWidth: width,
      fit: OverflowBoxFit.deferToChild,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: DsSpacing.page),
        child: Row(
          children: [
            for (final option in options) ...[
              if (option != options.first) const SizedBox(width: DsSpacing.xs),
              ChoiceChip(
                label: Text(label(option)),
                selected: option == selected,
                showCheckmark: false,
                onSelected: (_) => onSelected(option),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// "Today", "21 Dec", or "21 Dec 2025" for another year.
String logDateLabel(
  BuildContext context,
  AppFormatters f,
  DateTime date,
  DateTime now,
) {
  final local = date.toLocal();
  if (local.year == now.year &&
      local.month == now.month &&
      local.day == now.day) {
    return context.l10n.dateToday;
  }
  return local.year == now.year ? f.dayMonth(local) : f.fullDate(local);
}

/// A note typed with the phone's keyboard.
class NoteField extends StatelessWidget {
  const NoteField({super.key, required this.controller, this.focusNode});

  final TextEditingController controller;
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      focusNode: focusNode,
      maxLength: 200,
      minLines: 1,
      maxLines: 3,
      textCapitalization: TextCapitalization.sentences,
      decoration: InputDecoration(
        labelText: context.l10n.fieldNote,
        counterText: '',
      ),
    );
  }
}
