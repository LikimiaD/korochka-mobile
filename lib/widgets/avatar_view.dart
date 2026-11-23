import 'package:korochka/models/account.dart';
import 'package:material_ui/material_ui.dart';

class AvatarView extends StatelessWidget {
  const AvatarView({super.key, required this.avatar, required this.size});

  final Avatar avatar;
  final double size;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final pictureSize = size * 0.85;
    return CircleAvatar(
      radius: size / 2,
      backgroundColor: scheme.surfaceContainerLowest,
      child: Image.asset(
        'assets/images/${avatar.image}.png',
        width: pictureSize,
        height: pictureSize,
        errorBuilder: (context, error, stackTrace) {
          return Icon(
            Icons.person,
            size: size / 2,
            color: scheme.onSurfaceVariant,
          );
        },
      ),
    );
  }
}
