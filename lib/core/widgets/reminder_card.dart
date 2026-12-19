import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/ds_colors.dart';
import '../theme/tokens.dart';
import 'ds_card.dart';

enum DueStatus { ok, dueSoon, overdue }

extension DueStatusColor on DueStatus {
  Color color(DsColors colors) => switch (this) {
    DueStatus.ok => colors.brand,
    DueStatus.dueSoon => colors.dueSoon,
    DueStatus.overdue => colors.overdue,
  };
}

/// Circular progress towards a due date or distance.
class ProgressRing extends StatelessWidget {
  const ProgressRing({
    super.key,
    required this.progress,
    required this.color,
    this.size = 44,
    this.strokeWidth = 4,
    this.child,
  });

  final double progress;
  final Color color;
  final double size;
  final double strokeWidth;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: CustomPaint(
        painter: _RingPainter(
          progress: progress.clamp(0, 1).toDouble(),
          color: color,
          track: color.withValues(alpha: 0.16),
          strokeWidth: strokeWidth,
          clockwise: Directionality.of(context) == TextDirection.ltr,
        ),
        child: Center(child: child),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({
    required this.progress,
    required this.color,
    required this.track,
    required this.strokeWidth,
    required this.clockwise,
  });

  final double progress;
  final Color color;
  final Color track;
  final double strokeWidth;
  final bool clockwise;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final arcRect = rect.deflate(strokeWidth / 2);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(arcRect, 0, math.pi * 2, false, paint..color = track);
    final sweep = math.pi * 2 * progress * (clockwise ? 1 : -1);
    canvas.drawArc(arcRect, -math.pi / 2, sweep, false, paint..color = color);
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.progress != progress ||
      old.color != color ||
      old.clockwise != clockwise;
}

/// "Oil change / In 320 km" with a progress ring, amber when due soon and red
/// when overdue.
class ReminderCard extends StatelessWidget {
  const ReminderCard({
    super.key,
    required this.title,
    required this.dueText,
    required this.progress,
    required this.status,
    required this.icon,
    this.width = 156,
    this.onTap,
  });

  final String title;
  final String dueText;
  final double progress;
  final DueStatus status;
  final IconData icon;
  final double width;
  final VoidCallback? onTap;

  static const double _ringSize = 44;

  /// Height a horizontal strip of cards needs for these texts, measured with
  /// the user's own text size and fonts. A fixed height clips the last line
  /// when the phone's text is made larger, most of all in Urdu and Arabic,
  /// whose fonts sit taller than Latin ones.
  static double heightFor(
    BuildContext context,
    Iterable<({String title, String dueText})> items,
  ) {
    final text = Theme.of(context).textTheme;
    final scaler = MediaQuery.textScalerOf(context);
    final direction = Directionality.of(context);
    final locale = Localizations.maybeLocaleOf(context);
    double lineHeight(String value, TextStyle? style) {
      final painter = TextPainter(
        text: TextSpan(text: value, style: style),
        textDirection: direction,
        textScaler: scaler,
        locale: locale,
        maxLines: 1,
      )..layout();
      final height = painter.height;
      painter.dispose();
      return height;
    }

    var tallest = 0.0;
    for (final item in items) {
      final lines =
          lineHeight(item.title, text.titleSmall) +
          lineHeight(
            item.dueText,
            text.bodySmall?.copyWith(fontWeight: FontWeight.w600),
          );
      if (lines > tallest) tallest = lines;
    }
    // Card padding, ring, gaps; then round up so a fraction never clips.
    return (DsSpacing.md * 2 + _ringSize + DsSpacing.sm + 2 + tallest)
        .ceilToDouble();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.ds;
    final text = Theme.of(context).textTheme;
    final tone = status.color(colors);
    return SizedBox(
      width: width,
      child: DsCard(
        onTap: onTap,
        padding: const EdgeInsets.all(DsSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            ProgressRing(
              size: _ringSize,
              progress: progress,
              color: tone,
              child: Icon(icon, size: 20, color: tone),
            ),
            const SizedBox(height: DsSpacing.sm),
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: text.titleSmall,
            ),
            const SizedBox(height: 2),
            Text(
              dueText,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: text.bodySmall?.copyWith(
                color: status == DueStatus.ok ? colors.textSecondary : tone,
                fontWeight: status == DueStatus.ok ? null : FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
