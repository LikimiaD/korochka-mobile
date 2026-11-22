import 'package:korochka/theme.dart';
import 'package:material_ui/material_ui.dart';

class GlowBackground extends StatelessWidget {
  const GlowBackground({super.key, required this.glow, required this.child});

  final Alignment glow;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: RadialGradient(
          center: glow,
          radius: 0.9,
          colors: [
            AppColors.glowHot,
            AppColors.glowSoft,
            Theme.of(context).colorScheme.surface,
          ],
          stops: const [0, 0.35, 1],
        ),
      ),
      child: child,
    );
  }
}
