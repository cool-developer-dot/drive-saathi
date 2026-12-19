import 'package:material_ui/material_ui.dart';

import '../theme/tokens.dart';

/// Counts up to [value] when first shown; instant with reduce motion on.
class CountUpText extends StatelessWidget {
  const CountUpText({
    super.key,
    required this.value,
    required this.format,
    this.style,
  });

  final double value;
  final String Function(double value) format;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: value),
      duration: DsMotion.of(context, DsMotion.countUp),
      curve: DsMotion.standard,
      builder: (context, current, _) =>
          Text(format(current), maxLines: 1, softWrap: false, style: style),
    );
  }
}
