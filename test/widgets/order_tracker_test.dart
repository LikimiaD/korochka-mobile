import 'package:flutter_test/flutter_test.dart';
import 'package:korochka/models/order.dart';
import 'package:korochka/theme.dart';
import 'package:korochka/widgets/order_tracker.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('OrderTracker: in progress', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: const Scaffold(
          body: OrderTracker(status: OrderStatus.inProgress),
        ),
      ),
    );
    expect(find.byKey(const Key('step_done_0')), findsOneWidget);
    expect(find.byKey(const Key('step_done_1')), findsOneWidget);
    expect(find.byKey(const Key('step_todo_2')), findsOneWidget);
    expect(find.byKey(const Key('step_todo_3')), findsOneWidget);
    expect(find.text('Новый'), findsOneWidget);
    expect(find.text('Готовится'), findsOneWidget);
    expect(find.text('Готов к выдаче'), findsOneWidget);
    expect(find.text('Выдан'), findsOneWidget);
  });

  testWidgets('OrderTracker: completed', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: const Scaffold(body: OrderTracker(status: OrderStatus.completed)),
      ),
    );
    expect(find.byKey(const Key('step_done_0')), findsOneWidget);
    expect(find.byKey(const Key('step_done_1')), findsOneWidget);
    expect(find.byKey(const Key('step_done_2')), findsOneWidget);
    expect(find.byKey(const Key('step_done_3')), findsOneWidget);
  });

  testWidgets('OrderTracker: cancelled', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: const Scaffold(body: OrderTracker(status: OrderStatus.cancelled)),
      ),
    );
    expect(find.byKey(const Key('step_todo_0')), findsOneWidget);
    expect(find.byKey(const Key('step_todo_1')), findsOneWidget);
    expect(find.byKey(const Key('step_todo_2')), findsOneWidget);
    expect(find.byKey(const Key('step_todo_3')), findsOneWidget);
    expect(find.byKey(const Key('step_done_0')), findsNothing);
  });

  testWidgets('OrderTracker: without labels', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: const Scaffold(
          body: OrderTracker(status: OrderStatus.ready, showLabels: false),
        ),
      ),
    );
    expect(find.byKey(const Key('step_done_2')), findsOneWidget);
    expect(find.byKey(const Key('step_todo_3')), findsOneWidget);
    expect(find.text('Новый'), findsNothing);
    expect(find.text('Готов к выдаче'), findsNothing);
  });

  testWidgets('OrderTracker: no overflow at width 320', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: const Scaffold(
          body: Padding(
            padding: EdgeInsets.all(AppSpacing.xl),
            child: OrderTracker(status: OrderStatus.ready),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
