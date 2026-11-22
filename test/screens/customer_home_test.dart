import 'package:flutter_test/flutter_test.dart';
import 'package:korochka/data/bakery_store.dart';
import 'package:korochka/models/order.dart';
import 'package:korochka/screens/cart_screen.dart';
import 'package:korochka/screens/customer_home.dart';
import 'package:korochka/screens/order_details_screen.dart';
import 'package:korochka/screens/product_screen.dart';
import 'package:korochka/screens/profile_screen.dart';
import 'package:korochka/theme.dart';
import 'package:korochka/widgets/glass_panel.dart';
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
    await tester.drag(find.byType(ListView), const Offset(0, -300));
    await tester.pump();
    await tester.tap(find.byKey(const Key('add_1')));
    await tester.pumpAndSettle();
    expect(store.getCartQuantity(1), 1);
    expect(
      find.descendant(of: find.byType(NavigationBar), matching: find.text('1')),
      findsOneWidget,
    );
  });

  testWidgets('CustomerHome: tabs', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: CustomerHome(store: store),
      ),
    );
    final bar = find.byType(NavigationBar);
    expect(
      find.descendant(of: bar, matching: find.text('Каталог')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: bar, matching: find.text('Корзина')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: bar, matching: find.text('Профиль')),
      findsOneWidget,
    );
    expect(find.text('Заказы'), findsNothing);
    expect(find.byType(AppBar), findsNothing);
    expect(find.text('Корочка'), findsOneWidget);

    await tester.tap(find.descendant(of: bar, matching: find.text('Корзина')));
    await tester.pumpAndSettle();
    expect(find.byType(CartScreen), findsOneWidget);
    expect(find.text('Корзина пуста'), findsOneWidget);

    await tester.tap(find.descendant(of: bar, matching: find.text('Профиль')));
    await tester.pumpAndSettle();
    expect(find.byType(ProfileScreen), findsOneWidget);
    expect(find.text('Лики'), findsOneWidget);
  });

  testWidgets('CustomerHome: capsule appears after an order', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: CustomerHome(store: store),
      ),
    );
    expect(find.byKey(const Key('order_capsule')), findsNothing);

    store.addCartItem(store.findProduct(5)!);
    final order = store.placeOrder(
      pickupTime: DateTime(2026, 11, 16, 14, 30),
      paymentMethod: PaymentMethod.card,
    )!;
    await tester.pumpAndSettle();
    expect(find.text('Заказ №${order.number} принят'), findsOneWidget);
    expect(find.text('к 14:30'), findsOneWidget);

    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Корзина'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('order_capsule')), findsOneWidget);
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Профиль'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('order_capsule')), findsOneWidget);

    await tester.tap(find.byKey(const Key('order_capsule')));
    await tester.pumpAndSettle();
    expect(find.byType(OrderDetailsScreen), findsOneWidget);
  });

  testWidgets('CustomerHome: bar is glass over the content', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: CustomerHome(store: store),
      ),
    );
    expect(
      find.ancestor(
        of: find.byType(NavigationBar),
        matching: find.byType(GlassPanel),
      ),
      findsOneWidget,
    );
    expect(tester.widget<Scaffold>(find.byType(Scaffold)).extendBody, isTrue);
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
    await tester.drag(find.byType(ListView), const Offset(0, -400));
    await tester.pump();
    await tester.tap(find.byKey(const Key('product_1')));
    await tester.pumpAndSettle();
    expect(find.byType(ProductScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
