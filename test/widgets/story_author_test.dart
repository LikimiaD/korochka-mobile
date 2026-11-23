import 'package:flutter_test/flutter_test.dart';
import 'package:korochka/models/story.dart';
import 'package:korochka/theme.dart';
import 'package:korochka/widgets/story_author.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('StoryAuthor: letter and name of the author', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: Scaffold(
          body: StoryAuthor(
            story: const Story(
              productId: 5,
              authorName: 'Мария',
              image: 'story_1',
              caption: 'Мой завтрак по пятницам',
            ),
            onClose: () {},
          ),
        ),
      ),
    );
    expect(find.text('М'), findsOneWidget);
    expect(find.text('Мария'), findsOneWidget);
  });

  testWidgets('StoryAuthor: close button calls onClose', (tester) async {
    var closed = 0;
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: Scaffold(
          body: StoryAuthor(
            story: const Story(
              productId: 5,
              authorName: 'Мария',
              image: 'story_1',
              caption: 'Мой завтрак по пятницам',
            ),
            onClose: () => closed++,
          ),
        ),
      ),
    );
    await tester.tap(find.byKey(const Key('story_close')));
    expect(closed, 1);
  });
}
