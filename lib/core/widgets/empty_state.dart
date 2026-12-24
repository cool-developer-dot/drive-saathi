import 'package:material_ui/material_ui.dart';

import '../theme/ds_colors.dart';
import '../theme/tokens.dart';
import 'illustration.dart';
import 'pill_button.dart';

/// Designed empty state: an illustration, a title, one line and one action.
/// No screen in the app is ever blank or a bare spinner.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.drawing,
    required this.title,
    required this.body,
    this.actionLabel,
    this.onAction,
  });

  final Drawing drawing;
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
            Illustration(drawing),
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
