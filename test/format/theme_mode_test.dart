import 'package:flutter_test/flutter_test.dart';
import 'package:korochka/format/theme_mode.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('formatThemeMode', () {
    expect(formatThemeMode(ThemeMode.light), 'Светлая');
    expect(formatThemeMode(ThemeMode.dark), 'Тёмная');
    expect(formatThemeMode(ThemeMode.system), 'Как в системе');
  });
}
