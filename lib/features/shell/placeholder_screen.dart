import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';

import '../../core/l10n/labels.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/empty_state.dart';

/// Designed stand-in for screens scheduled in later weeks.
class PlaceholderScreen extends ConsumerWidget {
  const PlaceholderScreen({
    super.key,
    required this.title,
    required this.icon,
    required this.week,
    this.showAppBar = false,
  });

  final String title;
  final IconData icon;
  final int week;
  final bool showAppBar;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final f = ref.watch(formattersProvider);
    final body = Padding(
      padding: EdgeInsets.only(
        bottom: showAppBar ? 0 : DsSpacing.navClearance / 2,
      ),
      child: EmptyState(
        icon: icon,
        title: f.digits(l.comingSoon(week)),
        body: l.placeholderBody,
      ),
    );
    if (showAppBar) {
      return Scaffold(
        appBar: AppBar(title: Text(title)),
        body: body,
      );
    }
    return SafeArea(
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              DsSpacing.page,
              DsSpacing.md,
              DsSpacing.page,
              0,
            ),
            child: Text(
              title,
              style: Theme.of(context).textTheme.headlineMedium,
            ),
          ),
          Expanded(child: body),
        ],
      ),
    );
  }
}
