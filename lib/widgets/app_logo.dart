import 'package:korochka/widgets/app_illustration.dart';
import 'package:material_ui/material_ui.dart';

class AppLogo extends StatelessWidget {
  const AppLogo({super.key});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Image.asset(
      'assets/images/logo.png',
      width: 200,
      height: 200,
      fit: BoxFit.contain,
      errorBuilder: (context, error, stackTrace) {
        return Column(
          children: [
            const AppIllustration(
              name: 'glass_croissant',
              fallbackIcon: Icons.bakery_dining,
              size: 180,
            ),
            Text('Корочка', style: text.displaySmall),
            Text('Свежая выпечка к вашему приходу', style: text.bodyLarge),
          ],
        );
      },
    );
  }
}
