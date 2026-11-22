import 'package:material_ui/material_ui.dart';

String formatThemeMode(ThemeMode mode) {
  switch (mode) {
    case ThemeMode.light:
      return 'Светлая';
    case ThemeMode.dark:
      return 'Тёмная';
    case ThemeMode.system:
      return 'Как в системе';
  }
}
