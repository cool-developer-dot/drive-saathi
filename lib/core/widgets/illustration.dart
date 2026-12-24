import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../domain/enums.dart';
import '../theme/ds_colors.dart';

/// Every drawing in the app. All are drawn in code from the theme's colours,
/// so they fit light and dark and add nothing to the download.
enum Drawing {
  car,
  bike,
  ev,

  /// No vehicle yet.
  garage,

  /// No logs yet.
  receipt,
  chart,
  bell,

  /// Nothing matches the filters.
  search,
}

Drawing vehicleDrawing(VehicleType type) => switch (type) {
  VehicleType.car => Drawing.car,
  VehicleType.bike => Drawing.bike,
  VehicleType.ev => Drawing.ev,
};

/// A drawing on a 160 × 120 canvas. Vehicles face the way the text runs.
class Illustration extends StatelessWidget {
  const Illustration(
    this.drawing, {
    super.key,
    this.width = 160,
    this.muted = false,
  });

  final Drawing drawing;
  final double width;

  /// Grey instead of the brand colour, for a choice that is not selected.
  final bool muted;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(
      size: Size(width, width * 0.75),
      painter: _DrawingPainter(
        drawing,
        colors: context.ds,
        muted: muted,
        mirrored: Directionality.of(context) == TextDirection.rtl,
      ),
    ),
  );
}

class _DrawingPainter extends CustomPainter {
  const _DrawingPainter(
    this.drawing, {
    required this.colors,
    required this.muted,
    required this.mirrored,
  });

  final Drawing drawing;
  final DsColors colors;
  final bool muted;
  final bool mirrored;

  Color get _main => muted ? colors.textSecondary : colors.brand;
  Color get _accent => muted ? colors.textSecondary : colors.dueSoon;
  Color get _light =>
      Color.alphaBlend(_main.withValues(alpha: 0.28), colors.surfaceSolid);
  Color get _paper => colors.surfaceSolid;
  Color get _dark => Color.alphaBlend(
    colors.textPrimary.withValues(alpha: 0.75),
    colors.surfaceSolid,
  );

  static Paint _fill(Color color) => Paint()..color = color;

  static Paint _line(Color color, double width) => Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..strokeWidth = width
    ..color = color;

  static RRect _box(double x, double y, double w, double h, double radius) =>
      RRect.fromRectAndRadius(
        Rect.fromLTWH(x, y, w, h),
        Radius.circular(radius),
      );

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 160, size.height / 120);
    if (mirrored) {
      canvas
        ..translate(160, 0)
        ..scale(-1, 1);
    }
    switch (drawing) {
      case Drawing.car:
        _ground(canvas);
        _car(canvas);
      case Drawing.ev:
        _ground(canvas);
        _car(canvas);
        _charger(canvas);
      case Drawing.bike:
        _ground(canvas);
        _bike(canvas);
      case Drawing.garage:
        _backdrop(canvas);
        _garage(canvas);
      case Drawing.receipt:
        _backdrop(canvas);
        _receipt(canvas);
      case Drawing.chart:
        _backdrop(canvas);
        _chart(canvas);
      case Drawing.bell:
        _backdrop(canvas);
        _bell(canvas);
      case Drawing.search:
        _backdrop(canvas);
        _search(canvas);
    }
  }

  void _ground(Canvas canvas) => canvas.drawLine(
    const Offset(10, 101),
    const Offset(150, 101),
    _line(_main.withValues(alpha: 0.25), 3),
  );

  void _backdrop(Canvas canvas) => canvas.drawOval(
    const Rect.fromLTWH(12, 6, 136, 108),
    _fill(_main.withValues(alpha: 0.10)),
  );

  void _wheel(Canvas canvas, Offset centre, double radius) => canvas
    ..drawCircle(centre, radius, _fill(_dark))
    ..drawCircle(centre, radius * 0.5, _fill(_paper))
    ..drawCircle(centre, radius * 0.18, _fill(_dark));

  void _car(Canvas canvas) {
    final cabin = Path()
      ..moveTo(42, 62)
      ..cubicTo(50, 42, 56, 34, 70, 34)
      ..lineTo(92, 34)
      ..cubicTo(104, 34, 112, 44, 120, 62)
      ..close();
    final body = Path()
      ..moveTo(20, 88)
      ..lineTo(20, 72)
      ..cubicTo(20, 63, 27, 60, 38, 59)
      ..lineTo(118, 59)
      ..cubicTo(134, 61, 144, 66, 144, 78)
      ..lineTo(144, 88)
      ..cubicTo(144, 91, 142, 92, 140, 92)
      ..lineTo(24, 92)
      ..cubicTo(22, 92, 20, 91, 20, 88)
      ..close();
    canvas
      ..drawPath(cabin, _fill(_main))
      ..drawPath(body, _fill(_main))
      ..drawPath(
        Path()
          ..moveTo(53, 59)
          ..cubicTo(58, 46, 62, 41, 70, 41)
          ..lineTo(77, 41)
          ..lineTo(77, 59)
          ..close(),
        _fill(_light),
      )
      ..drawPath(
        Path()
          ..moveTo(84, 41)
          ..lineTo(91, 41)
          ..cubicTo(99, 41, 104, 48, 110, 59)
          ..lineTo(84, 59)
          ..close(),
        _fill(_light),
      )
      ..drawLine(
        const Offset(80.5, 64),
        const Offset(80.5, 84),
        _line(_paper.withValues(alpha: 0.35), 2),
      )
      ..drawRRect(_box(88, 67, 9, 3, 1.5), _fill(_paper))
      ..drawRRect(_box(136, 69, 8, 7, 3), _fill(_accent))
      ..drawRRect(_box(20, 70, 6, 8, 2.5), _fill(colors.overdue));
    _wheel(canvas, const Offset(47, 91), 13);
    _wheel(canvas, const Offset(116, 91), 13);
  }

  void _charger(Canvas canvas) => canvas
    ..drawPath(
      Path()
        ..moveTo(24, 66)
        ..cubicTo(8, 66, 8, 48, 12, 40),
      _line(_dark, 3),
    )
    ..drawPath(
      Path()
        ..moveTo(20, 8)
        ..lineTo(8, 27)
        ..lineTo(16, 27)
        ..lineTo(12, 40)
        ..lineTo(26, 20)
        ..lineTo(18, 20)
        ..close(),
      _fill(_accent),
    );

  void _bike(Canvas canvas) {
    const back = Offset(42, 82);
    const front = Offset(120, 82);
    canvas
      // Swing arm, frame and fork.
      ..drawLine(back, const Offset(72, 78), _line(_dark, 5))
      ..drawLine(const Offset(104, 46), front, _line(_dark, 5))
      ..drawLine(const Offset(100, 40), const Offset(92, 33), _line(_dark, 4.5))
      // Engine.
      ..drawRRect(_box(68, 66, 26, 20, 6), _fill(_dark))
      ..drawLine(const Offset(72, 72), const Offset(90, 72), _line(_paper, 2))
      ..drawLine(const Offset(72, 78), const Offset(90, 78), _line(_paper, 2))
      // Exhaust.
      ..drawLine(
        const Offset(72, 88),
        const Offset(34, 92),
        _line(_dark.withValues(alpha: 0.6), 5),
      )
      // Seat and tail.
      ..drawPath(
        Path()
          ..moveTo(26, 52)
          ..cubicTo(38, 48, 56, 52, 74, 54)
          ..lineTo(74, 62)
          ..lineTo(48, 64)
          ..cubicTo(38, 62, 30, 58, 26, 52)
          ..close(),
        _fill(_dark),
      )
      // Tank and side panel.
      ..drawPath(
        Path()
          ..moveTo(68, 56)
          ..cubicTo(72, 44, 86, 40, 100, 44)
          ..lineTo(106, 58)
          ..lineTo(92, 68)
          ..lineTo(66, 68)
          ..close(),
        _fill(_main),
      )
      ..drawPath(
        Path()
          ..moveTo(80, 53)
          ..cubicTo(84, 48, 92, 48, 97, 50),
        _line(_light, 3),
      )
      // Lamp.
      ..drawCircle(const Offset(110, 46), 7, _fill(_main))
      ..drawCircle(const Offset(113, 46), 4, _fill(_accent));
    for (final wheel in [back, front]) {
      canvas
        ..drawCircle(wheel, 17, _line(_dark, 6))
        ..drawCircle(wheel, 4, _fill(_dark));
    }
    canvas.drawArc(
      Rect.fromCircle(center: front, radius: 23),
      math.pi * 1.15,
      math.pi * 0.5,
      false,
      _line(_main, 4.5),
    );
  }

  void _garage(Canvas canvas) {
    canvas
      ..drawPath(
        Path()
          ..moveTo(26, 46)
          ..lineTo(80, 18)
          ..lineTo(134, 46)
          ..lineTo(134, 102)
          ..lineTo(26, 102)
          ..close(),
        _fill(_light),
      )
      ..drawPath(
        Path()
          ..moveTo(20, 49)
          ..lineTo(80, 17)
          ..lineTo(140, 49),
        _line(_main, 6),
      )
      ..drawRRect(_box(40, 54, 80, 48, 4), _fill(_paper));
    for (final y in const [58.0, 64.0]) {
      canvas.drawLine(Offset(45, y), Offset(115, y), _line(_light, 3));
    }
    canvas
      ..save()
      ..translate(80, 102)
      ..scale(0.44)
      ..translate(-82, -104);
    _car(canvas);
    canvas
      ..restore()
      ..drawLine(
        const Offset(16, 103),
        const Offset(144, 103),
        _line(_main.withValues(alpha: 0.4), 3),
      );
  }

  void _receipt(Canvas canvas) {
    final paper = Path()
      ..moveTo(50, 20)
      ..lineTo(110, 20)
      ..lineTo(110, 98);
    for (var x = 110.0; x > 50; x -= 10) {
      paper
        ..lineTo(x - 5, 92)
        ..lineTo(x - 10, 98);
    }
    paper.close();
    canvas
      ..drawPath(paper, _fill(_paper))
      ..drawPath(paper, _line(_main, 3));
    // A fuel drop, then what was paid.
    canvas
      ..drawPath(
        Path()
          ..moveTo(80, 27)
          ..cubicTo(86, 35, 89, 39, 89, 43)
          ..arcToPoint(const Offset(71, 43), radius: const Radius.circular(9))
          ..cubicTo(71, 39, 74, 35, 80, 27)
          ..close(),
        _fill(_main),
      )
      ..drawLine(const Offset(60, 61), const Offset(84, 61), _line(_light, 4))
      ..drawLine(const Offset(95, 61), const Offset(100, 61), _line(_light, 4))
      ..drawLine(const Offset(60, 70), const Offset(78, 70), _line(_light, 4))
      ..drawLine(const Offset(92, 70), const Offset(100, 70), _line(_light, 4))
      ..drawLine(const Offset(60, 81), const Offset(74, 81), _line(_accent, 4))
      ..drawLine(
        const Offset(86, 81),
        const Offset(100, 81),
        _line(_accent, 4),
      );
  }

  void _chart(Canvas canvas) {
    canvas
      ..drawRRect(_box(34, 24, 92, 74, 12), _fill(_paper))
      ..drawRRect(_box(34, 24, 92, 74, 12), _line(_main, 3));
    const heights = [18.0, 30.0, 24.0, 40.0];
    for (final (i, height) in heights.indexed) {
      canvas.drawRRect(
        _box(46 + i * 18, 88 - height, 12, height, 3),
        _fill(i == 3 ? _main : _light),
      );
    }
    canvas
      ..drawPath(
        Path()
          ..moveTo(48, 58)
          ..lineTo(68, 46)
          ..lineTo(86, 50)
          ..lineTo(108, 34),
        _line(_accent, 3.5),
      )
      ..drawCircle(const Offset(108, 34), 4.5, _fill(_accent));
  }

  void _bell(Canvas canvas) {
    canvas
      // A calendar page behind the bell.
      ..drawRRect(_box(34, 26, 70, 68, 10), _fill(_paper))
      ..drawRRect(_box(34, 26, 70, 68, 10), _line(_light, 3))
      ..drawRRect(_box(34, 26, 70, 16, 8), _fill(_light))
      ..drawLine(const Offset(52, 20), const Offset(52, 32), _line(_main, 4))
      ..drawLine(const Offset(86, 20), const Offset(86, 32), _line(_main, 4));
    for (final (i, x) in const [46.0, 60.0, 74.0].indexed) {
      for (final y in const [54.0, 68.0, 82.0]) {
        canvas.drawCircle(
          Offset(x, y),
          3.5,
          _fill(i == 1 && y == 68 ? _accent : _light),
        );
      }
    }
    canvas
      ..drawCircle(const Offset(108, 97), 6, _fill(_accent))
      ..drawPath(
        Path()
          ..moveTo(108, 46)
          ..cubicTo(94, 46, 88, 56, 88, 68)
          ..cubicTo(88, 82, 84, 86, 80, 92)
          ..lineTo(136, 92)
          ..cubicTo(132, 86, 128, 82, 128, 68)
          ..cubicTo(128, 56, 122, 46, 108, 46)
          ..close(),
        _fill(_main),
      )
      ..drawCircle(const Offset(108, 45), 4, _fill(_main))
      ..drawPath(
        Path()
          ..moveTo(97, 68)
          ..cubicTo(97, 60, 100, 56, 105, 54),
        _line(_light, 3),
      );
  }

  void _search(Canvas canvas) {
    for (final (i, y) in const [30.0, 52.0, 74.0].indexed) {
      canvas
        ..drawRRect(_box(30, y, 84, 17, 6), _fill(_paper))
        ..drawRRect(_box(30, y, 84, 17, 6), _line(_light, 2.5))
        ..drawCircle(Offset(41, y + 8.5), 4, _fill(_light))
        ..drawLine(
          Offset(52, y + 8.5),
          Offset(84 - i * 8, y + 8.5),
          _line(_light, 4),
        );
    }
    canvas
      ..drawLine(const Offset(112, 86), const Offset(128, 102), _line(_main, 9))
      ..drawCircle(const Offset(99, 73), 20, _fill(_paper))
      ..drawCircle(const Offset(99, 73), 20, _line(_main, 6))
      ..drawLine(const Offset(92, 66), const Offset(106, 80), _line(_accent, 4))
      ..drawLine(
        const Offset(106, 66),
        const Offset(92, 80),
        _line(_accent, 4),
      );
  }

  @override
  bool shouldRepaint(_DrawingPainter old) =>
      old.drawing != drawing ||
      old.colors != colors ||
      old.muted != muted ||
      old.mirrored != mirrored;
}
