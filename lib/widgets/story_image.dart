import 'package:korochka/models/story.dart';
import 'package:material_ui/material_ui.dart';

class StoryImage extends StatelessWidget {
  const StoryImage({super.key, required this.story, required this.iconSize});

  final Story story;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/images/${story.image}.jpg',
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) {
        return ColoredBox(
          color: Colors.black54,
          child: Icon(
            Icons.photo_camera_outlined,
            size: iconSize,
            color: Colors.white70,
          ),
        );
      },
    );
  }
}
