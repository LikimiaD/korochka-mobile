import 'package:korochka/widgets/glass_panel.dart';
import 'package:material_ui/material_ui.dart';

class ProfileMenu extends StatelessWidget {
  const ProfileMenu({
    super.key,
    required this.themeTitle,
    required this.onTheme,
    required this.onSecurity,
    required this.onLogout,
  });

  final String themeTitle;
  final VoidCallback onTheme;
  final VoidCallback onSecurity;
  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final error = theme.colorScheme.error;
    return GlassPanel(
      padding: EdgeInsets.zero,
      child: Material(
        type: MaterialType.transparency,
        child: Column(
          children: [
            ListTile(
              key: const Key('open_theme'),
              leading: const Icon(Icons.brightness_6_outlined),
              title: const Text('Тема'),
              trailing: Text(themeTitle, style: theme.textTheme.bodyMedium),
              onTap: onTheme,
            ),
            const Divider(height: 1),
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
