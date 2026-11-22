import 'package:flutter_test/flutter_test.dart';
import 'package:korochka/data/seed_products.dart';
import 'package:korochka/data/seed_stories.dart';

void main() {
  test('seedStories', () {
    final stories = seedStories();
    expect(stories.length, 5);
    final productIds = [for (final product in seedProducts()) product.id];
    for (final story in stories) {
      expect(productIds, contains(story.productId));
      expect(story.authorName, isNotEmpty);
      expect(story.caption, isNotEmpty);
    }
    expect(
      [for (final story in stories) story.image],
      ['story_1', 'story_2', 'story_3', 'story_4', 'story_5'],
    );
    expect([for (final story in stories) story.productId], [5, 5, 5, 7, 12]);
    expect(stories[3].authorName, 'Елена');
    expect(stories[3].caption, 'Ещё тёплая');
    expect(stories[4].authorName, 'Сергей');
    expect(stories[4].caption, 'Первый кофе дня');
  });
}
