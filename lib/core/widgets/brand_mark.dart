import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/ds_colors.dart';

/// The app icon, drawn in code: the gauge of `store/icon/make_icons.py`.
/// It looks the same in light and dark, like the icon on the home screen.
class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.size = 72});

  final double size;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(size: Size.square(size), painter: const _Gauge()),
  );
}

class _Gauge extends CustomPainter {
  const _Gauge();

  static double _radians(double degrees) => degrees * math.pi / 180;

  @override
  void paint(Canvas canvas, Size size) {
    final box = Offset.zero & size;
    canvas
      ..drawRRect(
        RRect.fromRectAndRadius(box, Radius.circular(size.width * 0.26)),
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [DsPalette.teal700, DsPalette.teal900],
          ).createShader(box),
      )
      // The icon's 108-unit canvas, of which 72 show.
      ..scale(size.width / 72)
      ..translate(-18, -18);
    const centre = Offset(54, 57);
    Paint line(Color color, double width) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = width
      ..color = color;
    void dial(double sweep, Color color) => canvas.drawArc(
      Rect.fromCircle(center: centre, radius: 24),
      _radians(150),
      _radians(sweep),
      false,
      line(color, 7),
    );
    dial(240, Colors.white.withValues(alpha: 0.35));
    dial(150, Colors.white);
    canvas
      ..drawLine(
        centre,
        centre + Offset.fromDirection(_radians(-48), 16),
        line(DsPalette.teal400, 6),
      )
      ..drawCircle(centre, 5.5, Paint()..color = DsPalette.teal400);
  }

  @override
  bool shouldRepaint(_Gauge oldDelegate) => false;
}
