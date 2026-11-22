import 'package:flutter_test/flutter_test.dart';
import 'package:korochka/data/bakery_store.dart';
import 'package:korochka/main.dart';
import 'package:korochka/models/order.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('demo scenario runs from start to finish', (tester) async {
    final store = BakeryStore(now: DateTime(2026, 11, 16, 10, 0));
    await tester.pumpWidget(KorochkaApp(store: store));

    await tester.tap(find.text('Регистрация'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('name_field')), 'Лики');
    await tester.enterText(find.byKey(const Key('phone_field')), '89001234567');
    await tester.enterText(find.byKey(const Key('password_field')), '1234');
    await tester.ensureVisible(find.byKey(const Key('auth_submit')));
    await tester.tap(find.byKey(const Key('auth_submit')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('oven_card')), findsOneWidget);
    await tester.tap(find.text('Выпечка'));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView), const Offset(0, -300));
    await tester.pump();
    await tester.tap(find.byKey(const Key('product_5')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(
      find.byKey(const Key('qty_plus'), skipOffstage: false),
    );
    await tester.pump();
    await tester.tap(find.byKey(const Key('qty_plus')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('add_to_cart')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Напитки'));
    await tester.pump();
    await tester.tap(find.text('Напитки'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('add_12')));
    await tester.pumpAndSettle();

    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Корзина'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Итого: 420 ₽'), findsOneWidget);
    await tester.tap(find.byKey(const Key('checkout_button')));
    await tester.pumpAndSettle();
    expect(find.text('Получатель: Лики, +79001234567'), findsOneWidget);
    await tester.tap(find.byKey(const Key('confirm_order')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('К моим заказам'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('order_106')), findsOneWidget);
    await tester.tap(find.byTooltip('Назад'));
    await tester.pumpAndSettle();
    expect(find.text('Заказ №106 принят'), findsOneWidget);

    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Профиль'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('0 / 6'), findsOneWidget);
    await tester.drag(find.byType(ListView), const Offset(0, -2000));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('logout')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('phone_field')),
      '+7 999 000-00-00',
    );
    await tester.enterText(find.byKey(const Key('password_field')), 'admin');
    await tester.ensureVisible(find.byKey(const Key('auth_submit')));
    await tester.tap(find.byKey(const Key('auth_submit')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('order_106')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('advance_status')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('advance_status')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('advance_status')));
    await tester.pumpAndSettle();
    expect(store.findOrder(106)!.status, OrderStatus.completed);
    await tester.tap(find.byTooltip('Назад'));
    await tester.pumpAndSettle();

    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Товары'),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('stock_switch_3')));
    await tester.pumpAndSettle();
    expect(store.findProduct(3)!.isAvailable, isTrue);
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Отчёт'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('1 655 ₽'), findsOneWidget);

    await tester.tap(find.byTooltip('Выйти'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('phone_field')), '89001234567');
    await tester.enterText(find.byKey(const Key('password_field')), '1234');
    await tester.ensureVisible(find.byKey(const Key('auth_submit')));
    await tester.tap(find.byKey(const Key('auth_submit')));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Профиль'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Выдан'), findsOneWidget);
    expect(find.text('1 / 6'), findsOneWidget);
    expect(find.text('Ещё 5 заказов — и круассан в подарок'), findsOneWidget);

    await tester.tap(find.byKey(const Key('order_106')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('repeat_order')));
    await tester.pumpAndSettle();
    expect(store.cartTotal, 420);
    expect(tester.takeException(), isNull);
  });
}
