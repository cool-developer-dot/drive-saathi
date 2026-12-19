import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Asks for alert permission when the first reminder is saved, if it was
/// not asked after onboarding. Filled in with the alerts.
Future<void> askForAlertsOnFirstReminder(
  BuildContext context,
  WidgetRef ref,
) async {}

/// Shown on Reminders while alerts are off. Filled in with the alerts.
class AlertsOffBanner extends ConsumerWidget {
  const AlertsOffBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => const SizedBox.shrink();
}
