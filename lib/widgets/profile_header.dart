import 'package:korochka/models/account.dart';
import 'package:korochka/theme.dart';
import 'package:korochka/widgets/app_illustration.dart';
import 'package:material_ui/material_ui.dart';

class ProfileHeader extends StatelessWidget {
  const ProfileHeader({super.key, required this.account});

  final Account account;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      spacing: AppSpacing.m,
      children: [
        CircleAvatar(
          radius: 36,
          backgroundColor: theme.colorScheme.surfaceContainerLowest,
          child: const AppIllustration(
            name: 'glass_croissant',
            fallbackIcon: Icons.bakery_dining,
            size: 56,
          ),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                account.name,
                style: theme.textTheme.headlineMedium,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              Text(account.phone, style: theme.textTheme.bodySmall),
            ],
          ),
        ),
      ],
    );
  }
}
