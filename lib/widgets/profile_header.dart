import 'package:korochka/models/account.dart';
import 'package:korochka/theme.dart';
import 'package:korochka/widgets/avatar_view.dart';
import 'package:korochka/widgets/glass_icon_button.dart';
import 'package:material_ui/material_ui.dart';

const double profileAvatarSize = 72;

class ProfileHeader extends StatelessWidget {
  const ProfileHeader({
    super.key,
    required this.account,
    required this.onEditAvatar,
  });

  final Account account;
  final VoidCallback onEditAvatar;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Row(
      spacing: AppSpacing.m,
      children: [
        SizedBox(
          width: profileAvatarSize + AppSpacing.m,
          height: profileAvatarSize + AppSpacing.m,
          child: Stack(
            children: [
              AvatarView(avatar: account.avatar, size: profileAvatarSize),
              Align(
                alignment: Alignment.bottomRight,
                child: GlassIconButton(
                  key: const Key('edit_avatar'),
                  icon: Icons.edit_outlined,
                  tooltip: 'Изменить аватар',
                  onPressed: onEditAvatar,
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                account.name,
                style: text.headlineMedium,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              Text(account.phone, style: text.bodySmall),
            ],
          ),
        ),
      ],
    );
  }
}
