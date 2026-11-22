import 'package:flutter_test/flutter_test.dart';
import 'package:korochka/data/seed_orders.dart';
import 'package:korochka/data/seed_reviews.dart';

void main() {
  test('seedReviews', () {
    final now = DateTime(2026, 11, 16, 10, 0);
    final reviews = seedReviews(now);
    expect(reviews.length, 14);

    final countByProduct = <int, int>{};
    for (final review in reviews) {
      expect(review.rating, inInclusiveRange(1, 5));
      expect(review.text, isNotEmpty);
      final daysAgo = now.difference(review.createdAt).inDays;
      expect(daysAgo, inInclusiveRange(1, 14));
      countByProduct[review.productId] =
          (countByProduct[review.productId] ?? 0) + 1;
    }
    expect(countByProduct, {1: 3, 2: 2, 4: 2, 5: 3, 7: 1, 10: 2, 12: 1});
  });

  test('seedReviews: authors are demo customers', () {
    final now = DateTime(2026, 11, 16, 10, 0);
    final nameByPhone = <String, String>{};
    for (final order in seedOrders(now)) {
      nameByPhone[order.customerPhone] = order.customerName;
    }
    for (final review in seedReviews(now)) {
      expect(nameByPhone[review.authorPhone], review.authorName);
    }
  });
}
