import 'dart:ui';

import 'package:material_ui/material_ui.dart';

class GlassCapsule extends StatelessWidget {
  const GlassCapsule({
    super.key,
    required this.child,
    this.color,
    this.borderRadius = const BorderRadius.all(Radius.circular(28)),
    this.blurSigma = 15,
  });

  final Widget child;
  final Color? color;
  final BorderRadius borderRadius;
  final double blurSigma;

  static Color surfaceColor(ColorScheme colors) =>
      colors.surface.withValues(alpha: 0.76);

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return ClipRRect(
      borderRadius: borderRadius,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: color ?? surfaceColor(colors),
            borderRadius: borderRadius,
            border: Border.all(
              color: colors.outlineVariant.withValues(alpha: 0.45),
            ),
          ),
          child: child,
        ),
      ),
    );
  }
}
