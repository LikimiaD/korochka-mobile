import 'package:flutter_test/flutter_test.dart';
import 'package:korochka/data/seed_news.dart';
import 'package:korochka/data/seed_products.dart';

void main() {
  test('seedNews', () {
    final news = seedNews();
    expect(news.length, 2);
    expect(news[0].title, 'Новинка: круассан с миндалём');
    expect(news[0].productId, 6);
    expect(news[1].title, 'Бородинский печём три раза в день');
    expect(news[1].productId, 2);
    final productIds = [for (final product in seedProducts()) product.id];
    expect(productIds, contains(6));
    expect(productIds, contains(2));
  });
}
