import 'package:korochka/theme.dart';
import 'package:korochka/widgets/app_illustration.dart';
import 'package:material_ui/material_ui.dart';

class AppLogo extends StatelessWidget {
  const AppLogo({super.key});

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/images/logo.png',
      width: 200,
      height: 200,
      fit: BoxFit.contain,
      errorBuilder: (context, error, stackTrace) {
        return const Column(
          children: [
            AppIllustration(name: 'hero', fallbackIcon: Icons.bakery_dining),
            Text('Корочка', style: AppTextStyles.screenTitle),
            Text(
              'Свежая выпечка к вашему приходу',
              style: AppTextStyles.caption,
            ),
          ],
        );
      },
    );
  }
}
