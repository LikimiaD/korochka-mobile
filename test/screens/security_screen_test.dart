import 'package:flutter_test/flutter_test.dart';
import 'package:korochka/data/bakery_store.dart';
import 'package:korochka/screens/profile_screen.dart';
import 'package:korochka/screens/security_screen.dart';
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

  testWidgets('SecurityScreen: fields and button', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: SecurityScreen(store: store),
      ),
    );
    expect(find.widgetWithText(AppBar, 'Безопасность'), findsOneWidget);
    expect(find.text('Смена пароля'), findsOneWidget);
    expect(find.text('Текущий пароль'), findsOneWidget);
    expect(find.text('Новый пароль'), findsOneWidget);
    expect(find.text('Повторите пароль'), findsOneWidget);
    expect(find.text('Сменить пароль'), findsOneWidget);
    expect(find.text('Неверный пароль'), findsNothing);
  });

  testWidgets('SecurityScreen: three errors at once', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: SecurityScreen(store: store),
      ),
    );
    await tester.enterText(
      find.byKey(const Key('current_password_field')),
      'wrong',
    );
    await tester.enterText(find.byKey(const Key('new_password_field')), '12');
    await tester.enterText(
      find.byKey(const Key('repeat_password_field')),
      '13',
    );
    await tester.tap(find.byKey(const Key('change_password')));
    await tester.pumpAndSettle();
    expect(find.text('Неверный пароль'), findsOneWidget);
    expect(find.text('Пароль — минимум 4 символа'), findsOneWidget);
    expect(find.text('Пароли не совпадают'), findsOneWidget);
    expect(find.byType(SecurityScreen), findsOneWidget);
    expect(store.checkPassword('1234'), isTrue);
  });

  testWidgets('SecurityScreen: password changed', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: Scaffold(body: ProfileScreen(store: store)),
      ),
    );
    await tester.drag(find.byType(ListView), const Offset(0, -2000));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('open_security')));
    await tester.pumpAndSettle();
    expect(find.byType(SecurityScreen), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('current_password_field')),
      '1234',
    );
    await tester.enterText(find.byKey(const Key('new_password_field')), '5678');
    await tester.enterText(
      find.byKey(const Key('repeat_password_field')),
      '5678',
    );
    await tester.tap(find.byKey(const Key('change_password')));
    await tester.pumpAndSettle();
    expect(find.byType(SecurityScreen), findsNothing);
    expect(find.text('Пароль изменён'), findsOneWidget);

    store.logoutAccount();
    expect(store.loginAccount(phone: '89001234567', password: '1234'), isFalse);
    expect(store.loginAccount(phone: '89001234567', password: '5678'), isTrue);
  });

  testWidgets('SecurityScreen: no overflow at width 320', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: SecurityScreen(store: store),
      ),
    );
    await tester.enterText(
      find.byKey(const Key('current_password_field')),
      'wrong',
    );
    await tester.enterText(find.byKey(const Key('new_password_field')), '12');
    await tester.enterText(
      find.byKey(const Key('repeat_password_field')),
      '13',
    );
    await tester.ensureVisible(find.byKey(const Key('change_password')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('change_password')));
    await tester.pumpAndSettle();
    expect(find.text('Неверный пароль'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
