import 'package:flutter_test/flutter_test.dart';
import 'package:korochka/data/bakery_store.dart';
import 'package:korochka/screens/staff_home.dart';
import 'package:korochka/theme.dart';
import 'package:korochka/widgets/glass_panel.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  late BakeryStore store;

  setUp(() {
    store = BakeryStore(now: DateTime(2026, 11, 16, 10, 0));
    store.loginAccount(phone: '+79990000000', password: 'admin');
  });

  testWidgets('StaffHome: opens the order queue', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: StaffHome(store: store),
      ),
    );
    expect(find.text('Очередь заказов'), findsOneWidget);
    expect(find.text('Заказ №104 · Олег'), findsOneWidget);
  });

  testWidgets('StaffHome: title changes with the tab', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: StaffHome(store: store),
      ),
    );
    await tester.tap(find.text('Товары'));
    await tester.pumpAndSettle();
    expect(find.text('Товары в наличии'), findsOneWidget);
    await tester.tap(find.text('Отчёт'));
    await tester.pumpAndSettle();
    expect(find.text('Отчёт за сегодня'), findsOneWidget);
  });

  testWidgets('StaffHome: logout returns to the auth screen', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: StaffHome(store: store),
      ),
    );
    await tester.tap(find.byTooltip('Выйти'));
    await tester.pumpAndSettle();
    expect(store.currentAccount, isNull);
    expect(find.byKey(const Key('auth_submit')), findsOneWidget);
  });

  testWidgets('StaffHome: no capsule', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: StaffHome(store: store),
      ),
    );
    expect(store.listStaffOrders(StaffOrdersFilter.active), isNotEmpty);
    expect(find.byKey(const Key('order_capsule')), findsNothing);
    expect(
      find.ancestor(
        of: find.byType(NavigationBar),
        matching: find.byType(GlassPanel),
      ),
      findsOneWidget,
    );
  });

  testWidgets('StaffHome: no overflow at width 320', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: StaffHome(store: store),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
