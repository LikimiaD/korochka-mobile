import 'package:flutter_test/flutter_test.dart';
import 'package:korochka/data/bakery_store.dart';
import 'package:korochka/main.dart';
import 'package:korochka/models/account.dart';
import 'package:korochka/models/order.dart';
import 'package:korochka/screens/auth_screen.dart';
import 'package:korochka/screens/product_screen.dart';
import 'package:korochka/screens/profile_screen.dart';
import 'package:korochka/screens/reviews_screen.dart';
import 'package:korochka/screens/story_screen.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets(
    'app flow: register, story, order, pickup, review and dark theme',
    (tester) async {
      final store = BakeryStore(now: DateTime(2026, 11, 16, 10, 0));
      await tester.pumpWidget(KorochkaApp(store: store));

      await tester.tap(find.text('Регистрация'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('name_field')), 'Лики');
      await tester.enterText(
        find.byKey(const Key('phone_field')),
        '89001234567',
      );
      await tester.enterText(find.byKey(const Key('password_field')), '1234');
      await tester.ensureVisible(find.byKey(const Key('auth_submit')));
      await tester.tap(find.byKey(const Key('auth_submit')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('oven_card')), findsOneWidget);
      expect(find.text('Из печи через'), findsOneWidget);
      await tester.tap(find.byKey(const Key('oven_open')));
      await tester.pumpAndSettle();
      expect(find.byType(ProductScreen), findsOneWidget);
      expect(find.text('Круассан классический'), findsOneWidget);
      expect(find.text('4,7'), findsOneWidget);
      expect(find.text('3 отзыва'), findsOneWidget);

      await tester.tap(find.byKey(const Key('open_stories')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byType(StoryScreen), findsOneWidget);
      expect(find.text('Мой завтрак по пятницам'), findsOneWidget);
      await tester.tap(find.byKey(const Key('story_add')));
      await tester.pump();
      expect(store.getCartQuantity(5), 1);
      await tester.tap(find.byKey(const Key('story_close')));
      await tester.pumpAndSettle();
      expect(find.byType(StoryScreen), findsNothing);

      await tester.tap(find.byKey(const Key('add_to_cart')));
      await tester.pumpAndSettle();
      expect(store.getCartQuantity(5), 2);
      await tester.ensureVisible(find.text('Напитки'));
      await tester.pump();
      await tester.tap(find.text('Напитки'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('add_12')));
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 5));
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
      await tester.tap(find.byKey(const Key('order_106')));
      await tester.pumpAndSettle();
      expect(find.text('Код выдачи'), findsOneWidget);
      expect(find.text('422'), findsOneWidget);
      await tester.tap(find.byTooltip('Назад'));
      await tester.pumpAndSettle();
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
      await tester.tap(find.byKey(const Key('edit_avatar')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('avatar_cup')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Готово'));
      await tester.pumpAndSettle();
      expect(store.currentAccount!.avatar, Avatar.cup);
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
      expect(find.text('Код выдачи: 422'), findsOneWidget);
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
      await tester.enterText(
        find.byKey(const Key('phone_field')),
        '89001234567',
      );
      await tester.enterText(find.byKey(const Key('password_field')), '1234');
      await tester.ensureVisible(find.byKey(const Key('auth_submit')));
      await tester.tap(find.byKey(const Key('auth_submit')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('oven_open')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('open_reviews')));
      await tester.pumpAndSettle();
      expect(find.byType(ReviewsScreen), findsOneWidget);
      await tester.tap(find.byKey(const Key('add_review')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('star_5')));
      await tester.enterText(
        find.byKey(const Key('review_field')),
        'Беру каждый день',
      );
      await tester.tap(find.byKey(const Key('review_submit')));
      await tester.pumpAndSettle();
      expect(find.text('Спасибо за отзыв'), findsOneWidget);
      expect(find.text('4 отзыва'), findsOneWidget);
      expect(store.listReviews(5).first.authorName, 'Лики');
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Назад'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Назад'));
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
      expect(store.currentAccount!.avatar, Avatar.cup);

      await tester.tap(find.byKey(const Key('order_106')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('repeat_order')));
      await tester.pumpAndSettle();
      expect(store.cartTotal, 420);
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Назад'));
      await tester.pumpAndSettle();

      await tester.drag(find.byType(ListView), const Offset(0, -2000));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('open_theme')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('theme_dark')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Готово'));
      await tester.pumpAndSettle();
      final profile = tester.element(find.byType(ProfileScreen));
      expect(Theme.of(profile).brightness, Brightness.dark);
      expect(find.text('Тёмная'), findsOneWidget);

      await tester.tap(find.byKey(const Key('logout')));
      await tester.pumpAndSettle();
      final auth = tester.element(find.byType(AuthScreen));
      expect(Theme.of(auth).brightness, Brightness.dark);
      expect(tester.takeException(), isNull);
    },
  );
}
