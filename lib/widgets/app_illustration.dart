import 'package:material_ui/material_ui.dart';

class AppIllustration extends StatelessWidget {
  const AppIllustration({
    super.key,
    required this.name,
    required this.fallbackIcon,
    this.size = 160,
  });

  final String name;
  final IconData fallbackIcon;
  final double size;

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    return Image.asset(
      'assets/images/$name.png',
      width: size,
      height: size,
      errorBuilder: (context, error, stackTrace) {
        return Icon(fallbackIcon, size: 64, color: muted);
      },
    );
  }
}
