import 'dart:ui' show ImageFilter;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../theme/ds_colors.dart';
import '../theme/tokens.dart';

/// Frosted glass for floating elements: the nav bar, vehicle switcher and the
/// quick-log sheet. Carries icons, labels and short titles only, never
/// numbers or paragraphs.
///
/// Falls back to a solid tinted surface on phones with 3 GB of RAM or less,
/// in battery saver, or when the user turns on "Reduce transparency".
class GlassSurface extends ConsumerWidget {
  const GlassSurface({
    super.key,
    required this.child,
    this.borderRadius = const BorderRadius.all(Radius.circular(DsRadii.pill)),
    this.padding = EdgeInsets.zero,
    this.elevated = true,
  });

  final Widget child;
  final BorderRadius borderRadius;
  final EdgeInsetsGeometry padding;
  final bool elevated;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.ds;
    final glass = ref.watch(glassEnabledProvider);

    final surface = DecoratedBox(
      decoration: BoxDecoration(
        color: glass ? colors.glassTint : colors.glassFallback,
        borderRadius: borderRadius,
        border: Border.all(color: colors.glassBorder),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: Padding(padding: padding, child: child),
      ),
    );

    final body = glass
        ? ClipRRect(
            borderRadius: borderRadius,
            child: BackdropFilter(
              filter: ImageFilter.blur(
                sigmaX: DsGlass.blurSigma,
                sigmaY: DsGlass.blurSigma,
              ),
              child: surface,
            ),
          )
        : surface;

    if (!elevated) return body;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: body,
    );
  }
}
