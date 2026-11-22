import 'package:korochka/widgets/glass_panel.dart';
import 'package:material_ui/material_ui.dart';

class ProfileMenu extends StatelessWidget {
  const ProfileMenu({
    super.key,
    required this.onSecurity,
    required this.onLogout,
  });

  final VoidCallback onSecurity;
  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    final error = Theme.of(context).colorScheme.error;
    return GlassPanel(
      padding: EdgeInsets.zero,
      child: Material(
        type: MaterialType.transparency,
        child: Column(
          children: [
            ListTile(
              key: const Key('open_security'),
              leading: const Icon(Icons.shield_outlined),
              title: const Text('Безопасность'),
              trailing: const Icon(Icons.chevron_right),
              onTap: onSecurity,
            ),
            const Divider(height: 1),
            ListTile(
              key: const Key('logout'),
              leading: const Icon(Icons.logout),
              title: const Text('Выйти'),
              iconColor: error,
              textColor: error,
              onTap: onLogout,
            ),
          ],
        ),
      ),
    );
  }
}
