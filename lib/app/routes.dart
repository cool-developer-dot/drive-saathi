import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/l10n/labels.dart';
import '../core/widgets/action_tile.dart';
import 'providers.dart';

abstract final class AppRoutes {
  static const loading = '/loading';
  static const onboarding = '/onboarding';
  static const home = '/home';
  static const history = '/history';
  static const reports = '/reports';
  static const reminders = '/reminders';
  static const addFuel = '/add-fuel';
  static const vehicles = '/vehicles';
  static const settings = '/settings';
  static const gallery = '/gallery';
}

/// Quick-log actions shared by the dashboard row and the + sheet. Expense,
/// service and odometer logging arrive in Week 2.
QuickLogActions quickLogActions(BuildContext context) {
  void comingSoon() {
    final f = ProviderScope.containerOf(context).read(formattersProvider);
    final message = f.digits(context.l10n.comingSoon(2));
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  return QuickLogActions(
    onFuel: () => context.push(AppRoutes.addFuel),
    onExpense: comingSoon,
    onService: comingSoon,
    onOdometer: comingSoon,
  );
}
