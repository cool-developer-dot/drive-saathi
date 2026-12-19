import 'package:material_ui/material_ui.dart';

import '../theme/ds_colors.dart';
import '../theme/tokens.dart';
import 'pill_button.dart';

/// Designed empty state: an illustration, a title, one line and one action.
/// No screen in the app is ever blank or a bare spinner.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.body,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String body;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final colors = context.ds;
    final text = Theme.of(context).textTheme;
    final content = Center(
      child: Padding(
        padding: const EdgeInsets.all(DsSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 104,
              height: 104,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  begin: AlignmentDirectional.topStart,
                  end: AlignmentDirectional.bottomEnd,
                  colors: [
                    colors.brand.withValues(alpha: 0.24),
                    colors.brand.withValues(alpha: 0.06),
                  ],
                ),
              ),
              child: Icon(icon, size: 48, color: colors.brand),
            ),
            const SizedBox(height: DsSpacing.lg),
            Text(title, textAlign: TextAlign.center, style: text.headlineSmall),
            const SizedBox(height: DsSpacing.xs),
            Text(
              body,
              textAlign: TextAlign.center,
              style: text.bodyMedium?.copyWith(color: colors.textSecondary),
            ),
            if (actionLabel != null) ...[
              const SizedBox(height: DsSpacing.lg),
              PillButton(label: actionLabel!, onPressed: onAction),
            ],
          ],
        ),
      ),
    );
    // Scrolls when a banner, large text or a small screen leaves too
    // little room; otherwise centred as before.
    return LayoutBuilder(
      builder: (context, constraints) {
        if (!constraints.hasBoundedHeight) return content;
        return SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: content,
          ),
        );
      },
    );
  }
}
