import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:korochka/models/account.dart';
import 'package:korochka/theme.dart';
import 'package:korochka/widgets/avatar_view.dart';
import 'package:material_ui/material_ui.dart';

class EmptyAssetBundle extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) {
    return Future.error('Asset $key is missing');
  }
}

void main() {
  testWidgets('AvatarView: person icon without a file', (tester) async {
    await tester.pumpWidget(
      DefaultAssetBundle(
        bundle: EmptyAssetBundle(),
        child: MaterialApp(
          theme: buildAppTheme(),
          home: const Scaffold(body: AvatarView(avatar: Avatar.cup, size: 72)),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.byIcon(Icons.person), findsOneWidget);
    expect(tester.getSize(find.byType(AvatarView)), const Size(72, 72));
  });

  testWidgets('AvatarView: picture of the avatar', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: const Scaffold(body: AvatarView(avatar: Avatar.cup, size: 72)),
      ),
    );
    final image = tester.widget<Image>(find.byType(Image));
    final picture = image.image as AssetImage;
    expect(picture.assetName, 'assets/images/avatar_cup.png');
  });

  testWidgets('AvatarView: picture takes 85 percent of the circle', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: const Scaffold(body: AvatarView(avatar: Avatar.cup, size: 80)),
      ),
    );
    final image = tester.widget<Image>(find.byType(Image));
    expect(image.width, 68);
    expect(image.height, 68);
  });
}
