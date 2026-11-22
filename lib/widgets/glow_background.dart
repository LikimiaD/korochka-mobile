import 'package:korochka/theme_colors.dart';
import 'package:material_ui/material_ui.dart';

class GlowBackground extends StatelessWidget {
  const GlowBackground({super.key, required this.glow, required this.child});

  final Alignment glow;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    var hot = AppColors.glowHot;
    var soft = AppColors.glowSoft;
    if (scheme.brightness == Brightness.dark) {
      hot = AppColors.darkGlowHot;
      soft = AppColors.darkGlowSoft;
    }
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: RadialGradient(
          center: glow,
          radius: 0.9,
          colors: [hot, soft, scheme.surface],
          stops: const [0, 0.35, 1],
        ),
      ),
      child: child,
    );
  }
}
