import 'package:flutter_test/flutter_test.dart';
import 'package:korochka/data/bakery_store.dart';
import 'package:korochka/screens/customer_home.dart';
import 'package:korochka/theme.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  late BakeryStore store;

  setUp(() {
    store = BakeryStore(now: DateTime(2026, 11, 16, 10, 0));
    store.registerAccount(
      name: 'Лики',
      phone: '89001234567',
      password: '1234',
    );
  });

  testWidgets('CustomerHome: кнопка «+» обновляет счётчик корзины', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: CustomerHome(store: store),
      ),
    );
    await tester.tap(find.byKey(const Key('add_1')));
    await tester.pumpAndSettle();
    expect(store.getCartQuantity(1), 1);
    expect(
      find.descendant(of: find.byType(NavigationBar), matching: find.text('1')),
      findsOneWidget,
    );
  });

  testWidgets('CustomerHome: заголовок меняется по вкладкам', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: CustomerHome(store: store),
      ),
    );
    expect(
      find.descendant(of: find.byType(AppBar), matching: find.text('Корочка')),
      findsOneWidget,
    );
    await tester.tap(find.text('Заказы'));
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byType(AppBar),
        matching: find.text('Мои заказы'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('CustomerHome: на ширине 320 нет переполнения', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: CustomerHome(store: store),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('Багет французский'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
