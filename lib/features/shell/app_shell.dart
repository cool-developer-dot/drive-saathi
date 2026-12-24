import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/routes.dart';
import '../../core/l10n/labels.dart';
import '../../core/widgets/action_tile.dart';
import '../../core/widgets/glass_bottom_nav.dart';
import '../reminders/alerts_ui.dart';
import 'online_start.dart';

/// The four main tabs under a floating glass nav bar.
class AppShell extends ConsumerWidget {
  const AppShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    return AlertsHost(
      onStarted: ref.read(onlineStartProvider).run,
      child: Scaffold(
        extendBody: true,
        body: navigationShell,
        bottomNavigationBar: GlassBottomNav(
          currentIndex: navigationShell.currentIndex,
          onSelect: (index) => navigationShell.goBranch(
            index,
            initialLocation: index == navigationShell.currentIndex,
          ),
          centerLabel: l.quickLogTitle,
          onCenterPressed: () =>
              showQuickLogSheet(context, quickLogActions(context)),
          items: [
            GlassNavItem(
              icon: Icons.home_outlined,
              selectedIcon: Icons.home_rounded,
              label: l.navHome,
            ),
            GlassNavItem(
              icon: Icons.receipt_long_outlined,
              selectedIcon: Icons.receipt_long_rounded,
              label: l.navHistory,
            ),
            GlassNavItem(
              icon: Icons.insights_outlined,
              selectedIcon: Icons.insights_rounded,
              label: l.navReports,
            ),
            GlassNavItem(
              icon: Icons.notifications_none_rounded,
              selectedIcon: Icons.notifications_rounded,
              label: l.navReminders,
            ),
          ],
        ),
      ),
    );
  }
}
