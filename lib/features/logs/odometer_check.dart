import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/l10n/labels.dart';

/// What to do with a log's odometer.
enum OdometerDecision {
  /// Not lower than before: save as it is.
  ok,

  /// Lower, and the driver says the meter was replaced: save and start a
  /// new count from this reading.
  meterReset,

  /// Lower by mistake: go back and fix it.
  fix,
}

/// Checks [odometerM] against the highest reading before [at] on the same
/// meter, leaving out the log being edited, and asks whether the meter was
/// replaced when the new reading is lower.
Future<OdometerDecision> checkOdometer(
  BuildContext context,
  WidgetRef ref, {
  required String vehicleId,
  required DateTime at,
  required int odometerM,
  String? editingId,
}) async {
  final timeline = await ref
      .read(vehicleRepositoryProvider)
      .timeline(vehicleId);
  final previous = timeline.highestUpTo(at.toUtc(), excludeLogId: editingId);
  if (previous == null || odometerM >= previous) return OdometerDecision.ok;
  if (!context.mounted) return OdometerDecision.fix;

  final l = context.l10n;
  final f = ref.read(formattersProvider);
  final replaced = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      icon: const Icon(Icons.speed_rounded),
      title: Text(l.meterLowerTitle),
      content: Text(
        l.meterLowerBody(
          f.distance(previous, unitLabel: l.distanceShort(f.distanceUnit)),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: Text(l.actionFixReading),
        ),
        FilledButton(
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: Text(l.actionMeterReplaced),
        ),
      ],
    ),
  );
  return replaced == true ? OdometerDecision.meterReset : OdometerDecision.fix;
}
