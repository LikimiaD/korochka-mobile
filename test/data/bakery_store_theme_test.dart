import 'package:flutter_test/flutter_test.dart';
import 'package:korochka/data/bakery_store.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('themeMode', () {
    final store = BakeryStore(now: DateTime(2026, 11, 16, 10, 0));
    expect(store.themeMode, ThemeMode.light);
    var notifications = 0;
    store.addListener(() => notifications++);

    store.setThemeMode(ThemeMode.dark);
    expect(store.themeMode, ThemeMode.dark);
    expect(notifications, 1);

    store.setThemeMode(ThemeMode.system);
    expect(store.themeMode, ThemeMode.system);
    expect(notifications, 2);
  });

  test('themeMode: stays after logout', () {
    final store = BakeryStore(now: DateTime(2026, 11, 16, 10, 0));
    store.registerAccount(
      name: 'Лики',
      phone: '89001234567',
      password: '1234',
    );
    store.setThemeMode(ThemeMode.dark);
    store.logoutAccount();
    expect(store.themeMode, ThemeMode.dark);
  });
}
