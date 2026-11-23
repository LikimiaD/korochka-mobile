import 'package:korochka/models/story.dart';
import 'package:korochka/theme.dart';
import 'package:material_ui/material_ui.dart';

class StoryAuthor extends StatelessWidget {
  const StoryAuthor({super.key, required this.story, required this.onClose});

  final Story story;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Row(
      spacing: AppSpacing.m,
      children: [
        CircleAvatar(
          backgroundColor: Colors.white,
          child: Text(
            story.authorName[0],
            style: text.titleSmall?.copyWith(color: Colors.black),
          ),
        ),
        Expanded(
          child: Text(
            story.authorName,
            style: text.titleMedium?.copyWith(color: Colors.white),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        IconButton(
          key: const Key('story_close'),
          onPressed: onClose,
          icon: const Icon(Icons.close),
          color: Colors.white,
        ),
      ],
    );
  }
}
