import 'package:flutter_test/flutter_test.dart';
import 'package:korochka/data/bakery_store.dart';
import 'package:korochka/main.dart';
import 'package:korochka/screens/customer_home.dart';
import 'package:korochka/widgets/glass_panel.dart';
import 'package:korochka/widgets/glow_background.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  late BakeryStore store;

  setUp(() {
    store = BakeryStore(now: DateTime(2026, 11, 16, 10, 0));
  });

  testWidgets('AuthScreen: form sits on glass', (tester) async {
    await tester.pumpWidget(KorochkaApp(store: store));
    expect(
      find.ancestor(
        of: find.byKey(const Key('phone_field')),
        matching: find.byType(GlassPanel),
      ),
      findsOneWidget,
    );
    expect(find.text('Телефон'), findsOneWidget);
    expect(find.text('Пароль'), findsOneWidget);
    expect(find.byType(GlowBackground), findsOneWidget);
  });

  testWidgets('AuthScreen: no overflow at width 320', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(KorochkaApp(store: store));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Регистрация'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('auth_submit')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('auth_submit')));
    await tester.pumpAndSettle();
    expect(find.text('Введите имя (минимум 2 буквы)'), findsOneWidget);
    expect(
      find.text('Введите телефон в формате +7 900 123-45-67'),
      findsOneWidget,
    );
    expect(find.text('Пароль — минимум 4 символа'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('AuthScreen: login form without the name field by default', (
    tester,
  ) async {
    await tester.pumpWidget(KorochkaApp(store: store));
    expect(find.text('Войти'), findsOneWidget);
    expect(find.byKey(const Key('name_field')), findsNothing);
  });

  testWidgets('AuthScreen: registration opens the catalog', (tester) async {
    await tester.pumpWidget(KorochkaApp(store: store));
    await tester.tap(find.text('Регистрация'));
    await tester.pumpAndSettle();
    expect(find.text('Зарегистрироваться'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('name_field')), 'Лики');
    await tester.enterText(
      find.byKey(const Key('phone_field')),
      '8 900 123-45-67',
    );
    await tester.enterText(find.byKey(const Key('password_field')), '1234');
    await tester.ensureVisible(find.byKey(const Key('auth_submit')));
    await tester.tap(find.byKey(const Key('auth_submit')));
    await tester.pumpAndSettle();
    expect(store.currentAccount!.phone, '+79001234567');
    expect(find.text('Багет французский'), findsOneWidget);
    expect(find.byKey(const Key('auth_submit')), findsNothing);
  });

  testWidgets('AuthScreen: empty registration shows three errors', (
    tester,
  ) async {
    await tester.pumpWidget(KorochkaApp(store: store));
    await tester.tap(find.text('Регистрация'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('auth_submit')));
    await tester.tap(find.byKey(const Key('auth_submit')));
    await tester.pumpAndSettle();
    expect(find.text('Введите имя (минимум 2 буквы)'), findsOneWidget);
    expect(
      find.text('Введите телефон в формате +7 900 123-45-67'),
      findsOneWidget,
    );
    expect(find.text('Пароль — минимум 4 символа'), findsOneWidget);
    expect(store.currentAccount, isNull);
  });

  testWidgets('AuthScreen: taken phone is not registered', (tester) async {
    store.registerAccount(
      name: 'Лики',
      phone: '89001234567',
      password: '1234',
    );
    store.logoutAccount();
    await tester.pumpWidget(KorochkaApp(store: store));
    await tester.tap(find.text('Регистрация'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('name_field')), 'Другой');
    await tester.enterText(
      find.byKey(const Key('phone_field')),
      '+7 900 123 45 67',
    );
    await tester.enterText(find.byKey(const Key('password_field')), '5678');
    await tester.ensureVisible(find.byKey(const Key('auth_submit')));
    await tester.tap(find.byKey(const Key('auth_submit')));
    await tester.pumpAndSettle();
    expect(find.text('Этот телефон уже зарегистрирован'), findsOneWidget);
    expect(store.currentAccount, isNull);
  });

  testWidgets('AuthScreen: login with a wrong password shows an error', (
    tester,
  ) async {
    store.registerAccount(
      name: 'Лики',
      phone: '89001234567',
      password: '1234',
    );
    store.logoutAccount();
    await tester.pumpWidget(KorochkaApp(store: store));
    await tester.enterText(find.byKey(const Key('phone_field')), '89001234567');
    await tester.enterText(find.byKey(const Key('password_field')), '0000');
    await tester.ensureVisible(find.byKey(const Key('auth_submit')));
    await tester.tap(find.byKey(const Key('auth_submit')));
    await tester.pumpAndSettle();
    expect(find.text('Неверный телефон или пароль'), findsOneWidget);
    expect(store.currentAccount, isNull);
  });

  testWidgets('AuthScreen: login and logout', (tester) async {
    store.registerAccount(
      name: 'Лики',
      phone: '89001234567',
      password: '1234',
    );
    store.logoutAccount();
    await tester.pumpWidget(KorochkaApp(store: store));
    await tester.enterText(find.byKey(const Key('phone_field')), '89001234567');
    await tester.enterText(find.byKey(const Key('password_field')), '1234');
    await tester.ensureVisible(find.byKey(const Key('auth_submit')));
    await tester.tap(find.byKey(const Key('auth_submit')));
    await tester.pumpAndSettle();
    expect(find.text('Багет французский'), findsOneWidget);
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Профиль'),
      ),
    );
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView), const Offset(0, -2000));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('logout')));
    await tester.pumpAndSettle();
    expect(store.currentAccount, isNull);
    expect(find.byKey(const Key('auth_submit')), findsOneWidget);
    expect(find.text('Багет французский'), findsNothing);
  });

  testWidgets('AuthScreen: admin login opens the staff panel', (tester) async {
    await tester.pumpWidget(KorochkaApp(store: store));
    await tester.enterText(
      find.byKey(const Key('phone_field')),
      '+7 999 000-00-00',
    );
    await tester.enterText(find.byKey(const Key('password_field')), 'admin');
    await tester.ensureVisible(find.byKey(const Key('auth_submit')));
    await tester.tap(find.byKey(const Key('auth_submit')));
    await tester.pumpAndSettle();
    expect(find.text('Очередь заказов'), findsOneWidget);
    expect(find.text('Багет французский'), findsNothing);
  });

  testWidgets('AuthScreen: customer login does not open the staff panel', (
    tester,
  ) async {
    store.registerAccount(
      name: 'Лики',
      phone: '89001234567',
      password: '1234',
    );
    store.logoutAccount();
    await tester.pumpWidget(KorochkaApp(store: store));
    await tester.enterText(find.byKey(const Key('phone_field')), '89001234567');
    await tester.enterText(find.byKey(const Key('password_field')), '1234');
    await tester.ensureVisible(find.byKey(const Key('auth_submit')));
    await tester.tap(find.byKey(const Key('auth_submit')));
    await tester.pumpAndSettle();
    expect(find.text('Очередь заказов'), findsNothing);
    expect(find.text('Багет французский'), findsOneWidget);
  });

  testWidgets('AuthScreen: no registration when it is closed', (tester) async {
    final closedStore = BakeryStore(
      now: DateTime(2026, 11, 16, 10, 0),
      isRegistrationOpen: false,
    );
    await tester.pumpWidget(KorochkaApp(store: closedStore));
    expect(find.text('Регистрация'), findsNothing);
    expect(find.text('Вход'), findsNothing);
    expect(find.byKey(const Key('name_field')), findsNothing);
    expect(find.text('Войти'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('phone_field')),
      '+7 900 111-22-33',
    );
    await tester.enterText(find.byKey(const Key('password_field')), 'anna');
    await tester.ensureVisible(find.byKey(const Key('auth_submit')));
    await tester.tap(find.byKey(const Key('auth_submit')));
    await tester.pumpAndSettle();
    expect(closedStore.currentAccount!.name, 'Анна');
    expect(find.byType(CustomerHome), findsOneWidget);
  });
}
