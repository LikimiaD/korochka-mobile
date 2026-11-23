import 'package:material_ui/material_ui.dart';

class StoryShade extends StatelessWidget {
  const StoryShade({super.key});

  @override
  Widget build(BuildContext context) {
    return const DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.black54,
            Colors.transparent,
            Colors.transparent,
            Colors.black54,
          ],
          stops: [0, 0.25, 0.55, 1],
        ),
      ),
    );
  }
}
