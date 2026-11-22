import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:korochka/data/bakery_store.dart';
import 'package:korochka/models/account.dart';
import 'package:korochka/models/order.dart';
import 'package:korochka/screens/auth_screen.dart';
import 'package:korochka/screens/avatar_sheet.dart';
import 'package:korochka/screens/my_orders_screen.dart';
import 'package:korochka/screens/product_screen.dart';
import 'package:korochka/screens/profile_screen.dart';
import 'package:korochka/screens/security_screen.dart';
import 'package:korochka/screens/theme_sheet.dart';
import 'package:korochka/theme.dart';
import 'package:korochka/widgets/avatar_view.dart';
import 'package:korochka/widgets/order_tracker.dart';
import 'package:korochka/widgets/profile_header.dart';
import 'package:material_ui/material_ui.dart';

class EmptyAssetBundle extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) {
    return Future.error('Asset $key is missing');
  }
}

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

  testWidgets('ProfileScreen: name, phone and empty card', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: Scaffold(body: ProfileScreen(store: store)),
      ),
    );
    expect(find.text('Лики'), findsOneWidget);
    expect(find.text('+79001234567'), findsOneWidget);
    expect(find.text('Карта гостя'), findsOneWidget);
    expect(find.text('0 / 6'), findsOneWidget);
    expect(
      find.text('Первый штамп — за первый полученный заказ'),
      findsOneWidget,
    );
    expect(find.text('Мои заказы'), findsOneWidget);
    expect(find.text('У вас пока нет заказов'), findsOneWidget);
    expect(find.byType(OrderTracker), findsNothing);
  });

  testWidgets('ProfileScreen: icons without files', (tester) async {
    await tester.pumpWidget(
      DefaultAssetBundle(
        bundle: EmptyAssetBundle(),
        child: MaterialApp(
          theme: buildAppTheme(),
          home: Scaffold(body: ProfileScreen(store: store)),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(
      find.descendant(
        of: find.byType(ProfileHeader),
        matching: find.byIcon(Icons.person),
      ),
      findsOneWidget,
    );
    expect(find.byIcon(Icons.receipt_long_outlined), findsOneWidget);
  });

  testWidgets('ProfileScreen: avatar sheet', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: Scaffold(body: ProfileScreen(store: store)),
      ),
    );
    final header = find.byType(ProfileHeader);
    final avatar = find.descendant(
      of: header,
      matching: find.byType(AvatarView),
    );
    expect(tester.widget<AvatarView>(avatar).avatar, Avatar.croissant);

    await tester.tap(find.byKey(const Key('edit_avatar')));
    await tester.pumpAndSettle();
    expect(find.byType(AvatarSheet), findsOneWidget);
    expect(find.text('Аватар'), findsOneWidget);

    await tester.tap(find.byKey(const Key('avatar_cup')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Готово'));
    await tester.pumpAndSettle();
    expect(find.byType(AvatarSheet), findsNothing);
    expect(tester.widget<AvatarView>(avatar).avatar, Avatar.cup);
  });

  testWidgets('ProfileScreen: theme row', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: Scaffold(body: ProfileScreen(store: store)),
      ),
    );
    await tester.drag(find.byType(ListView), const Offset(0, -2000));
    await tester.pumpAndSettle();
    expect(find.text('Тема'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const Key('open_theme')),
        matching: find.text('Светлая'),
      ),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const Key('open_theme')));
    await tester.pumpAndSettle();
    expect(find.byType(ThemeSheet), findsOneWidget);
    await tester.tap(find.byKey(const Key('theme_dark')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Готово'));
    await tester.pumpAndSettle();
    expect(find.byType(ThemeSheet), findsNothing);
    expect(store.themeMode, ThemeMode.dark);
    expect(
      find.descendant(
        of: find.byKey(const Key('open_theme')),
        matching: find.text('Тёмная'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('ProfileScreen: security row', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: Scaffold(body: ProfileScreen(store: store)),
      ),
    );
    await tester.drag(find.byType(ListView), const Offset(0, -2000));
    await tester.pumpAndSettle();
    expect(find.text('Безопасность'), findsOneWidget);
    await tester.tap(find.byKey(const Key('open_security')));
    await tester.pumpAndSettle();
    expect(find.byType(SecurityScreen), findsOneWidget);
    await tester.tap(find.byTooltip('Назад'));
    await tester.pumpAndSettle();
    expect(find.byType(SecurityScreen), findsNothing);
  });

  testWidgets('ProfileScreen: newest order with a tracker', (tester) async {
    store.addCartItem(store.findProduct(5)!, quantity: 2);
    store.placeOrder(
      pickupTime: DateTime(2026, 11, 16, 12, 0),
      paymentMethod: PaymentMethod.cash,
    );
    store.addCartItem(store.findProduct(12)!);
    store.placeOrder(
      pickupTime: DateTime(2026, 11, 16, 14, 30),
      paymentMethod: PaymentMethod.card,
    );
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: Scaffold(body: ProfileScreen(store: store)),
      ),
    );
    expect(find.text('Заказ №107'), findsOneWidget);
    expect(find.text('сегодня, 14:30 · 180 ₽'), findsOneWidget);
    expect(find.text('Заказ №106'), findsNothing);
    expect(find.text('У вас пока нет заказов'), findsNothing);
    final tracker = tester.widget<OrderTracker>(find.byType(OrderTracker));
    expect(tracker.status, OrderStatus.created);
    expect(tracker.showLabels, isFalse);
  });

  testWidgets('ProfileScreen: loyalty card updates', (tester) async {
    store.addCartItem(store.findProduct(5)!, quantity: 2);
    store.addCartItem(store.findProduct(12)!);
    store.placeOrder(
      pickupTime: DateTime(2026, 11, 16, 14, 30),
      paymentMethod: PaymentMethod.card,
    );
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: Scaffold(body: ProfileScreen(store: store)),
      ),
    );
    expect(find.text('0 / 6'), findsOneWidget);
    store.advanceOrderStatus(106);
    store.advanceOrderStatus(106);
    store.advanceOrderStatus(106);
    await tester.pump();
    expect(find.text('1 / 6'), findsOneWidget);
    expect(find.text('Ещё 5 заказов — и круассан в подарок'), findsOneWidget);
    expect(find.text('Выдан'), findsOneWidget);
  });

  testWidgets('ProfileScreen: all orders', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: Scaffold(body: ProfileScreen(store: store)),
      ),
    );
    await tester.tap(find.byKey(const Key('all_orders')));
    await tester.pumpAndSettle();
    expect(find.byType(MyOrdersScreen), findsOneWidget);
    expect(find.widgetWithText(AppBar, 'Мои заказы'), findsOneWidget);
  });

  testWidgets('ProfileScreen: news opens the product', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: Scaffold(body: ProfileScreen(store: store)),
      ),
    );
    expect(find.text('Новости'), findsOneWidget);
    expect(find.text('Новинка: круассан с миндалём'), findsOneWidget);
    expect(
      find.text('Бородинский печём три раза в день', skipOffstage: false),
      findsOneWidget,
    );
    await tester.ensureVisible(find.text('Новинка: круассан с миндалём'));
    await tester.pump();
    await tester.tap(find.text('Новинка: круассан с миндалём'));
    await tester.pumpAndSettle();
    final screen = tester.widget<ProductScreen>(find.byType(ProductScreen));
    expect(screen.product.id, 6);
    expect(find.text('В корзину · 170 ₽'), findsOneWidget);
  });

  testWidgets('ProfileScreen: logout', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: Scaffold(body: ProfileScreen(store: store)),
      ),
    );
    await tester.drag(find.byType(ListView), const Offset(0, -2000));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('logout')));
    await tester.pumpAndSettle();
    expect(find.byType(AuthScreen), findsOneWidget);
    expect(find.byType(ProfileScreen), findsNothing);
    expect(store.currentAccount, isNull);
  });

  testWidgets('ProfileScreen: no overflow at width 320', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    store.addCartItem(store.findProduct(11)!, quantity: 20);
    store.placeOrder(
      pickupTime: DateTime(2026, 11, 16, 14, 30),
      paymentMethod: PaymentMethod.card,
    );
    store.advanceOrderStatus(106);
    store.advanceOrderStatus(106);
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: Scaffold(body: ProfileScreen(store: store)),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Готов к выдаче'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.drag(find.byType(ListView), const Offset(0, -2000));
    await tester.pumpAndSettle();
    expect(find.text('Выйти'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
