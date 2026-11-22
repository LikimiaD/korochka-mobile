import 'package:flutter_test/flutter_test.dart';
import 'package:korochka/data/bakery_store.dart';
import 'package:korochka/models/order.dart';

void main() {
  late BakeryStore store;

  setUp(() {
    store = BakeryStore(now: DateTime(2026, 11, 16, 10, 0));
  });

  test('listReviews', () {
    final reviews = store.listReviews(5);
    expect(reviews.length, 3);
    expect(reviews[0].authorName, 'Мария');
    expect(reviews[1].authorName, 'Олег');
    expect(reviews[2].authorName, 'Анна');
    expect(reviews[0].createdAt.isAfter(reviews[1].createdAt), isTrue);
    expect(reviews[1].createdAt.isAfter(reviews[2].createdAt), isTrue);
    expect(store.listReviews(3), isEmpty);
  });

  test('getProductRating', () {
    expect(store.getProductRating(5), closeTo(4.67, 0.01));
    expect(store.getProductRating(2), 5.0);
    expect(store.getProductRating(3), isNull);
  });

  test('canAddReview: needs a completed order with the product', () {
    expect(store.canAddReview(5), isFalse);

    store.loginAccount(phone: '+79990000000', password: 'admin');
    expect(store.canAddReview(5), isFalse);
    store.logoutAccount();

    store.registerAccount(
      name: 'Лики',
      phone: '89001234567',
      password: '1234',
    );
    expect(store.canAddReview(5), isFalse);

    store.addCartItem(store.findProduct(5)!);
    final order = store.placeOrder(
      pickupTime: DateTime(2026, 11, 16, 12, 0),
      paymentMethod: PaymentMethod.cash,
    )!;
    expect(order.status, OrderStatus.created);
    expect(store.canAddReview(5), isFalse);

    store.advanceOrderStatus(order.number);
    store.advanceOrderStatus(order.number);
    store.advanceOrderStatus(order.number);
    expect(order.status, OrderStatus.completed);
    expect(store.canAddReview(5), isTrue);
    expect(store.canAddReview(1), isFalse);
  });

  test('canAddReview: belongs to the current customer', () {
    store.registerAccount(
      name: 'Лики',
      phone: '89001234567',
      password: '1234',
    );
    store.addCartItem(store.findProduct(5)!);
    final order = store.placeOrder(
      pickupTime: DateTime(2026, 11, 16, 12, 0),
      paymentMethod: PaymentMethod.cash,
    )!;
    store.advanceOrderStatus(order.number);
    store.advanceOrderStatus(order.number);
    store.advanceOrderStatus(order.number);
    expect(store.canAddReview(5), isTrue);

    store.logoutAccount();
    store.registerAccount(name: 'Анна', phone: '89007654321', password: '1234');
    expect(store.canAddReview(5), isFalse);

    store.logoutAccount();
    store.loginAccount(phone: '89001234567', password: '1234');
    expect(store.canAddReview(5), isTrue);
  });

  test('addReview: one review per customer', () {
    store.registerAccount(
      name: 'Лики',
      phone: '89001234567',
      password: '1234',
    );
    store.addCartItem(store.findProduct(5)!);
    final order = store.placeOrder(
      pickupTime: DateTime(2026, 11, 16, 12, 0),
      paymentMethod: PaymentMethod.cash,
    )!;
    store.advanceOrderStatus(order.number);
    store.advanceOrderStatus(order.number);
    store.advanceOrderStatus(order.number);
    var notifications = 0;
    store.addListener(() => notifications++);

    expect(
      store.addReview(productId: 5, rating: 3, text: '  Нормально  '),
      isTrue,
    );
    expect(notifications, 1);
    final newest = store.listReviews(5).first;
    expect(newest.authorName, 'Лики');
    expect(newest.authorPhone, '+79001234567');
    expect(newest.rating, 3);
    expect(newest.text, 'Нормально');
    expect(newest.createdAt, DateTime(2026, 11, 16, 10, 0));
    expect(store.getProductRating(5), 4.25);

    expect(store.canAddReview(5), isFalse);
    expect(store.addReview(productId: 5, rating: 5, text: 'Ещё раз'), isFalse);
    expect(store.listReviews(5).length, 4);
  });

  test('addReview: invalid input', () {
    store.registerAccount(
      name: 'Лики',
      phone: '89001234567',
      password: '1234',
    );
    store.addCartItem(store.findProduct(5)!);
    final order = store.placeOrder(
      pickupTime: DateTime(2026, 11, 16, 12, 0),
      paymentMethod: PaymentMethod.cash,
    )!;
    store.advanceOrderStatus(order.number);
    store.advanceOrderStatus(order.number);
    store.advanceOrderStatus(order.number);

    expect(store.addReview(productId: 5, rating: 0, text: 'Хорошо'), isFalse);
    expect(store.addReview(productId: 5, rating: 6, text: 'Хорошо'), isFalse);
    expect(store.addReview(productId: 5, rating: 4, text: 'ок'), isFalse);
    expect(store.listReviews(5).length, 3);
  });

  test('addReview: not allowed without a completed order', () {
    store.registerAccount(
      name: 'Лики',
      phone: '89001234567',
      password: '1234',
    );
    expect(store.addReview(productId: 5, rating: 5, text: 'Хорошо'), isFalse);
    expect(store.listReviews(5).length, 3);
  });

  test('hasOwnReview', () {
    expect(store.hasOwnReview(5), isFalse);
    store.registerAccount(
      name: 'Лики',
      phone: '89001234567',
      password: '1234',
    );
    store.addCartItem(store.findProduct(5)!);
    final order = store.placeOrder(
      pickupTime: DateTime(2026, 11, 16, 12, 0),
      paymentMethod: PaymentMethod.cash,
    )!;
    store.advanceOrderStatus(order.number);
    store.advanceOrderStatus(order.number);
    store.advanceOrderStatus(order.number);
    expect(store.hasOwnReview(5), isFalse);

    store.addReview(productId: 5, rating: 5, text: 'Хорошо');
    expect(store.hasOwnReview(5), isTrue);
    expect(store.hasOwnReview(1), isFalse);

    store.logoutAccount();
    expect(store.hasOwnReview(5), isFalse);
  });
}
