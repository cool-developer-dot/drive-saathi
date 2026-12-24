import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/widgets/action_tile.dart';

abstract final class AppRoutes {
  static const loading = '/loading';
  static const onboarding = '/onboarding';
  static const home = '/home';
  static const history = '/history';
  static const reports = '/reports';
  static const reminders = '/reminders';
  static const addFuel = '/add-fuel';
  static const addExpense = '/add-expense';
  static const addService = '/add-service';
  static const addOdometer = '/add-odometer';
  static const vehicles = '/vehicles';
  static const addVehicle = '/vehicles/new';
  static const editVehicle = '/vehicles/edit';
  static const settings = '/settings';
  static const backup = '/backup';
  static const about = '/about';
  static const gallery = '/gallery';
  static const feedback = '/feedback';
  static const pro = '/pro';

  /// Pages the store app does not have.
  static const devOnly = {gallery};

  static const addReminder = '/reminders/new';
  static const editReminder = '/reminders/edit';
  static const reminderDone = '/reminders/done';

  /// The Reminders tab with reminder [id] opened.
  /// Each call is a new request, so the same reminder opens again when
  /// asked twice.
  static String openReminder(String id) => Uri(
    path: reminders,
    queryParameters: {'open': id, 'n': '${++_openCount}'},
  ).toString();

  static int _openCount = 0;

  /// The same form as [form], opened to edit the saved entry [id].
  static String edit(String form, String id) =>
      Uri(path: form, queryParameters: {'id': id}).toString();
}

/// Quick-log actions shared by the dashboard row and the + sheet.
QuickLogActions quickLogActions(BuildContext context) => QuickLogActions(
  onFuel: () => context.push(AppRoutes.addFuel),
  onExpense: () => context.push(AppRoutes.addExpense),
  onService: () => context.push(AppRoutes.addService),
  onOdometer: () => context.push(AppRoutes.addOdometer),
);
