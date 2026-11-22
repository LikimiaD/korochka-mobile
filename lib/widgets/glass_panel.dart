import 'dart:ui';

import 'package:korochka/theme.dart';
import 'package:material_ui/material_ui.dart';

class GlassPanel extends StatelessWidget {
  const GlassPanel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppSpacing.l),
    this.radius = AppRadius.glass,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final plate = Theme.of(context).colorScheme.surfaceContainerLowest;
    final corners = BorderRadius.circular(radius);
    return ClipRRect(
      borderRadius: corners,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            color: plate.withValues(alpha: glassOpacity),
            border: Border.all(color: plate.withValues(alpha: glassRimOpacity)),
            borderRadius: corners,
          ),
          child: child,
        ),
      ),
    );
  }
}
