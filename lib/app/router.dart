import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../domain/preferences.dart';
import '../features/about/about_screen.dart';
import '../features/backup/backup_screen.dart';
import '../features/dashboard/dashboard_screen.dart';
import '../features/feedback/feedback_screen.dart';
import '../features/fuel/add_fuel_screen.dart';
import '../features/gallery/component_gallery_screen.dart';
import '../features/history/history_screen.dart';
import '../features/logs/expense_screen.dart';
import '../features/logs/odometer_screen.dart';
import '../features/logs/service_screen.dart';
import '../features/onboarding/onboarding_screen.dart';
import '../features/pro/pro_screen.dart';
import '../features/reminders/reminder_form_screen.dart';
import '../features/reminders/reminders_screen.dart';
import '../features/reports/reports_screen.dart';
import '../features/settings/settings_screen.dart';
import '../features/shell/app_shell.dart';
import '../features/vehicles/vehicle_form_screen.dart';
import '../features/vehicles/vehicles_screen.dart';
import 'flavor.dart';
import 'providers.dart';
import 'routes.dart';

enum _Gate { loading, onboarding, ready }

_Gate _gateFor(AsyncValue<AppPreferences> prefs) => switch (prefs) {
  AsyncData(:final value) =>
    value.onboardingDone ? _Gate.ready : _Gate.onboarding,
  AsyncError() => _Gate.onboarding,
  _ => _Gate.loading,
};

final routerProvider = Provider<GoRouter>((ref) {
  final gate = ValueNotifier(_gateFor(ref.read(preferencesProvider)));
  ref.listen(preferencesProvider, (_, next) => gate.value = _gateFor(next));
  final isDev = ref.read(appFlavorProvider).isDev;

  final router = GoRouter(
    navigatorKey: ref.read(rootNavigatorKeyProvider),
    initialLocation: AppRoutes.loading,
    refreshListenable: gate,
    redirect: (context, state) {
      final path = state.matchedLocation;
      switch (gate.value) {
        case _Gate.loading:
          return path == AppRoutes.loading ? null : AppRoutes.loading;
        case _Gate.onboarding:
          return path == AppRoutes.onboarding ? null : AppRoutes.onboarding;
        case _Gate.ready:
          if (path == AppRoutes.loading || path == AppRoutes.onboarding) {
            return AppRoutes.home;
          }
          if (AppRoutes.devOnly.contains(path) && !isDev) return AppRoutes.home;
          return null;
      }
    },
    routes: [
      GoRoute(
        path: AppRoutes.loading,
        builder: (context, state) => const _LoadingScreen(),
      ),
      GoRoute(
        path: AppRoutes.onboarding,
        builder: (context, state) => const OnboardingScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => AppShell(navigationShell: shell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.home,
                builder: (context, state) => const DashboardScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.history,
                builder: (context, state) => const HistoryScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.reports,
                builder: (context, state) => const ReportsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.reminders,
                builder: (context, state) => RemindersScreen(
                  openId: state.uri.queryParameters['open'],
                  openRequest: state.uri.query,
                ),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.addFuel,
        pageBuilder: (context, state) =>
            _formPage(AddFuelScreen(editId: state.uri.queryParameters['id'])),
      ),
      GoRoute(
        path: AppRoutes.addExpense,
        pageBuilder: (context, state) =>
            _formPage(ExpenseScreen(editId: state.uri.queryParameters['id'])),
      ),
      GoRoute(
        path: AppRoutes.addService,
        pageBuilder: (context, state) =>
            _formPage(ServiceScreen(editId: state.uri.queryParameters['id'])),
      ),
      GoRoute(
        path: AppRoutes.addOdometer,
        pageBuilder: (context, state) =>
            _formPage(OdometerScreen(editId: state.uri.queryParameters['id'])),
      ),
      GoRoute(
        path: AppRoutes.addReminder,
        pageBuilder: (context, state) => _formPage(
          ReminderFormScreen(vehicleId: state.uri.queryParameters['vehicle']),
        ),
      ),
      GoRoute(
        path: AppRoutes.editReminder,
        pageBuilder: (context, state) => _formPage(
          ReminderFormScreen(editId: state.uri.queryParameters['id']),
        ),
      ),
      GoRoute(
        path: AppRoutes.reminderDone,
        pageBuilder: (context, state) => _formPage(
          MarkDoneScreen(reminderId: state.uri.queryParameters['id'] ?? ''),
        ),
      ),
      GoRoute(
        path: AppRoutes.vehicles,
        builder: (context, state) => const VehiclesScreen(),
      ),
      GoRoute(
        path: AppRoutes.addVehicle,
        pageBuilder: (context, state) => _formPage(const VehicleFormScreen()),
      ),
      GoRoute(
        path: AppRoutes.editVehicle,
        pageBuilder: (context, state) => _formPage(
          VehicleFormScreen(editId: state.uri.queryParameters['id']),
        ),
      ),
      GoRoute(
        path: AppRoutes.settings,
        builder: (context, state) => const SettingsScreen(),
      ),
      GoRoute(
        path: AppRoutes.backup,
        builder: (context, state) => const BackupScreen(),
      ),
      GoRoute(
        path: AppRoutes.about,
        builder: (context, state) => const AboutScreen(),
      ),
      GoRoute(
        path: AppRoutes.feedback,
        builder: (context, state) => const FeedbackScreen(),
      ),
      GoRoute(
        path: AppRoutes.pro,
        builder: (context, state) => const ProScreen(),
      ),
      if (includesDevTools)
        GoRoute(
          path: AppRoutes.gallery,
          builder: (context, state) => const ComponentGalleryScreen(),
        ),
    ],
  );

  ref.onDispose(() {
    router.dispose();
    gate.dispose();
  });
  return router;
});

/// Forms slide up and close with an X.
Page<void> _formPage(Widget child) =>
    MaterialPage(fullscreenDialog: true, child: child);

class _LoadingScreen extends StatelessWidget {
  const _LoadingScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Icon(
          Icons.directions_car_rounded,
          size: 56,
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    );
  }
}
