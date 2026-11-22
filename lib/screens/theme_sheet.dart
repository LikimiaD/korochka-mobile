import 'package:korochka/data/bakery_store.dart';
import 'package:korochka/format/theme_mode.dart';
import 'package:korochka/theme.dart';
import 'package:material_ui/material_ui.dart';

class ThemeSheet extends StatelessWidget {
  const ThemeSheet({super.key, required this.store});

  final BakeryStore store;

  @override
  Widget build(BuildContext context) {
    const modes = [ThemeMode.light, ThemeMode.dark, ThemeMode.system];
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
          spacing: AppSpacing.s,
          children: [
            Text('Тема', style: Theme.of(context).textTheme.headlineSmall),
            for (final mode in modes) _buildOption(context, mode),
            FilledButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Готово'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOption(BuildContext context, ThemeMode mode) {
    Widget? check;
    if (store.themeMode == mode) {
      check = Icon(
        Icons.check_circle,
        color: Theme.of(context).colorScheme.tertiary,
      );
    }
    return ListTile(
      key: Key('theme_${mode.name}'),
      title: Text(formatThemeMode(mode)),
      trailing: check,
      onTap: () => store.setThemeMode(mode),
    );
  }
}
