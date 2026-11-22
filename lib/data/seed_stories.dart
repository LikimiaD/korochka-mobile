import 'package:korochka/models/story.dart';

List<Story> seedStories() {
  return const [
    Story(
      productId: 5,
      authorName: 'Мария',
      image: 'story_1',
      caption: 'Мой завтрак по пятницам',
    ),
    Story(
      productId: 5,
      authorName: 'Олег',
      image: 'story_2',
      caption: 'Взял два, один не доехал',
    ),
    Story(
      productId: 5,
      authorName: 'Анна',
      image: 'story_3',
      caption: 'С капучино — идеально',
    ),
    Story(
      productId: 7,
      authorName: 'Елена',
      image: 'story_4',
      caption: 'Ещё тёплая',
    ),
    Story(
      productId: 12,
      authorName: 'Сергей',
      image: 'story_5',
      caption: 'Первый кофе дня',
    ),
  ];
}
