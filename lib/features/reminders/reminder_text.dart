import 'package:material_ui/material_ui.dart';

import '../../core/format/app_formatters.dart';
import '../../core/l10n/labels.dart';
import '../../core/widgets/reminder_card.dart';
import '../../domain/enums.dart';
import '../../domain/reminders.dart';
import '../../l10n/gen/app_localizations.dart';

/// How reminders read and look, shared by the dashboard, the Reminders
/// screen and the alerts.
extension ReminderText on AppLocalizations {
  String reminderTitle(ReminderInfo r) {
    final custom = r.customTitle?.trim();
    if (r.kind == ReminderKind.custom && custom != null && custom.isNotEmpty) {
      return custom;
    }
    return reminder(r.kind);
  }

  /// "Overdue", "In 320 km", "In 12 days", or null when there is nothing
  /// to count down to.
  String? reminderDueText(ReminderStatus s, AppFormatters f) {
    if (s.stage == ReminderStage.overdue) return dueOverdue;
    if (s.distanceFirst && s.metresLeft != null) {
      return dueInDistance(
        f.distance(s.metresLeft!, unitLabel: distanceShort(f.distanceUnit)),
      );
    }
    if (s.daysLeft != null) return f.digits(dueInDays(s.daysLeft!));
    if (s.metresLeft != null) {
      return dueInDistance(
        f.distance(s.metresLeft!, unitLabel: distanceShort(f.distanceUnit)),
      );
    }
    return null;
  }
}

extension ReminderLook on ReminderStatus {
  DueStatus get dueStatus => switch (stage) {
    ReminderStage.overdue => DueStatus.overdue,
    ReminderStage.dueSoon => DueStatus.dueSoon,
    _ => DueStatus.ok,
  };
}

IconData reminderIcon(ReminderKind kind) => switch (kind) {
  ReminderKind.oilChange => Icons.oil_barrel_rounded,
  ReminderKind.service => Icons.build_rounded,
  ReminderKind.insurance => Icons.shield_rounded,
  ReminderKind.tokenTax || ReminderKind.registration => Icons.receipt_rounded,
  ReminderKind.custom => Icons.event_rounded,
};
