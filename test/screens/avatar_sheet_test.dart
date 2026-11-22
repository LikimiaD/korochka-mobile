import 'package:flutter_test/flutter_test.dart';
import 'package:korochka/data/bakery_store.dart';
import 'package:korochka/models/account.dart';
import 'package:korochka/screens/avatar_sheet.dart';
import 'package:korochka/theme.dart';
import 'package:korochka/widgets/avatar_view.dart';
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

  testWidgets('AvatarSheet: choosing an avatar', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => showModalBottomSheet<void>(
                context: context,
                isScrollControlled: true,
                builder: (context) => AvatarSheet(store: store),
              ),
              child: const Text('Открыть'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Открыть'));
    await tester.pumpAndSettle();
    expect(find.text('Аватар'), findsOneWidget);
    expect(find.byType(AvatarView), findsNWidgets(6));

    await tester.tap(find.byKey(const Key('avatar_cup')));
    await tester.pumpAndSettle();
    expect(store.currentAccount!.avatar, Avatar.cup);

    await tester.tap(find.text('Готово'));
    await tester.pumpAndSettle();
    expect(find.byType(AvatarSheet), findsNothing);
    expect(store.currentAccount!.avatar, Avatar.cup);
  });

  testWidgets('AvatarSheet: no overflow at width 320', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => showModalBottomSheet<void>(
                context: context,
                isScrollControlled: true,
                builder: (context) => AvatarSheet(store: store),
              ),
              child: const Text('Открыть'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Открыть'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Готово'), findsOneWidget);
    expect(find.byKey(const Key('avatar_cake')), findsOneWidget);
  });
}
