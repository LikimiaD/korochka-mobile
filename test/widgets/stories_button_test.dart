import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:korochka/data/seed_stories.dart';
import 'package:korochka/theme.dart';
import 'package:korochka/widgets/stories_button.dart';
import 'package:material_ui/material_ui.dart';

class EmptyAssetBundle extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) {
    return Future.error('Asset $key is missing');
  }
}

void main() {
  testWidgets('StoriesButton', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      DefaultAssetBundle(
        bundle: EmptyAssetBundle(),
        child: MaterialApp(
          theme: buildAppTheme(),
          home: Scaffold(
            body: Center(
              child: StoriesButton(stories: seedStories(), onTap: () => taps++),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Истории гостей'), findsOneWidget);
    expect(find.byIcon(Icons.photo_camera_outlined), findsNWidgets(3));

    await tester.tap(find.byKey(const Key('open_stories')));
    expect(taps, 1);
  });

  testWidgets('StoriesButton: no overflow in a narrow box', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: Scaffold(
          body: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: 200,
              child: StoriesButton(stories: seedStories(), onTap: () {}),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Истории гостей'), findsOneWidget);
  });
}
