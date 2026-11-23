import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:korochka/data/bakery_store.dart';
import 'package:korochka/main.dart';
import 'package:korochka/screens/auth_screen.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('KorochkaApp: phone width in a wide window', (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final store = BakeryStore(now: DateTime(2026, 11, 16, 10, 0));
    await tester.pumpWidget(KorochkaApp(store: store));
    await tester.pumpAndSettle();
    expect(tester.getSize(find.byType(AuthScreen)).width, 480);
  });

  testWidgets('KorochkaApp: full width on a phone', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final store = BakeryStore(now: DateTime(2026, 11, 16, 10, 0));
    await tester.pumpWidget(KorochkaApp(store: store));
    await tester.pumpAndSettle();
    expect(tester.getSize(find.byType(AuthScreen)).width, 390);
  });

  testWidgets('KorochkaApp: switches to the dark theme', (tester) async {
    final store = BakeryStore(now: DateTime(2026, 11, 16, 10, 0));
    await tester.pumpWidget(KorochkaApp(store: store));
    await tester.pumpAndSettle();
    final screen = tester.element(find.byType(AuthScreen));
    expect(Theme.of(screen).brightness, Brightness.light);

    store.setThemeMode(ThemeMode.dark);
    await tester.pumpAndSettle();
    expect(Theme.of(screen).brightness, Brightness.dark);
    expect(Theme.of(screen).colorScheme.surface, const Color(0xFF14100D));

    store.setThemeMode(ThemeMode.light);
    await tester.pumpAndSettle();
    expect(Theme.of(screen).brightness, Brightness.light);
  });

  testWidgets('KorochkaApp: lists scroll with a mouse drag', (tester) async {
    final store = BakeryStore(now: DateTime(2026, 11, 16, 10, 0));
    await tester.pumpWidget(KorochkaApp(store: store));
    await tester.pumpAndSettle();
    final screen = tester.element(find.byType(AuthScreen));
    expect(
      ScrollConfiguration.of(screen).dragDevices,
      contains(PointerDeviceKind.mouse),
    );
  });
}
