import 'package:korochka/theme.dart';
import 'package:material_ui/material_ui.dart';

class GlassIconButton extends StatelessWidget {
  const GlassIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.tooltip,
  });

  final IconData icon;
  final VoidCallback onPressed;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final plate = Theme.of(context).colorScheme.surfaceContainerLowest;
    return IconButton.outlined(
      onPressed: onPressed,
      tooltip: tooltip,
      style: IconButton.styleFrom(
        backgroundColor: plate.withValues(alpha: glassOpacity),
        side: BorderSide(color: plate.withValues(alpha: glassRimOpacity)),
      ),
      icon: Icon(icon),
    );
  }
}

class GlassBackButton extends StatelessWidget {
  const GlassBackButton({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: GlassIconButton(
        icon: Icons.arrow_back_ios_new,
        tooltip: 'Назад',
        onPressed: () => Navigator.pop(context),
      ),
    );
  }
}
