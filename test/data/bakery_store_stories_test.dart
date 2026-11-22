import 'package:flutter_test/flutter_test.dart';
import 'package:korochka/data/bakery_store.dart';

void main() {
  test('listStories', () {
    final store = BakeryStore(now: DateTime(2026, 11, 16, 10, 0));
    final stories = store.listStories(5);
    expect(stories.length, 3);
    expect(stories[0].authorName, 'Мария');
    expect(stories[0].caption, 'Мой завтрак по пятницам');
    expect(stories[1].authorName, 'Олег');
    expect(stories[1].caption, 'Взял два, один не доехал');
    expect(stories[2].authorName, 'Анна');
    expect(stories[2].caption, 'С капучино — идеально');
    expect(store.listStories(1), isEmpty);
  });
}
