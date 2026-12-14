import 'package:flutter_test/flutter_test.dart';
import 'package:korochka/widgets/story_tap_zones.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('StoryTapZones: left half goes back', (tester) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    var previous = 0;
    var next = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: StoryTapZones(onPrevious: () => previous++, onNext: () => next++),
      ),
    );
    await tester.tapAt(const Offset(100, 400));
    expect(previous, 1);
    expect(next, 0);
  });

  testWidgets('StoryTapZones: right half goes forward', (tester) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    var previous = 0;
    var next = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: StoryTapZones(onPrevious: () => previous++, onNext: () => next++),
      ),
    );
    await tester.tapAt(const Offset(300, 400));
    expect(previous, 0);
    expect(next, 1);
  });
}
