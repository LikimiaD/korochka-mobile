import 'package:korochka/data/bakery_store.dart';
import 'package:korochka/models/account.dart';
import 'package:korochka/theme.dart';
import 'package:korochka/widgets/avatar_view.dart';
import 'package:material_ui/material_ui.dart';

const double avatarTileSize = 70;

class AvatarSheet extends StatelessWidget {
  const AvatarSheet({super.key, required this.store});

  final BakeryStore store;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      minimum: const EdgeInsets.fromLTRB(
        AppSpacing.l,
        0,
        AppSpacing.l,
        AppSpacing.l,
      ),
      child: ListenableBuilder(
        listenable: store,
        builder: (context, child) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.l,
          children: [
            Text('Аватар', style: Theme.of(context).textTheme.headlineSmall),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: AppSpacing.m,
              runSpacing: AppSpacing.m,
              children: [
                for (final avatar in Avatar.values) _buildTile(context, avatar),
              ],
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Готово'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTile(BuildContext context, Avatar avatar) {
    final isSelected = store.currentAccount?.avatar == avatar;
    var ring = Colors.transparent;
    if (isSelected) {
      ring = Theme.of(context).colorScheme.tertiary;
    }
    return GestureDetector(
      key: Key('avatar_${avatar.name}'),
      onTap: () => store.setAvatar(avatar),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.xs),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: ring, width: 3),
        ),
        child: AvatarView(avatar: avatar, size: avatarTileSize),
      ),
    );
  }
}
