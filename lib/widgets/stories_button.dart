import 'package:korochka/models/story.dart';
import 'package:korochka/theme.dart';
import 'package:korochka/widgets/story_image.dart';
import 'package:material_ui/material_ui.dart';

const double storyThumbnailSize = 32;

class StoriesButton extends StatelessWidget {
  const StoriesButton({super.key, required this.stories, required this.onTap});

  final List<Story> stories;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return GestureDetector(
      key: const Key('open_stories'),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.xs),
        decoration: ShapeDecoration(
          color: theme.colorScheme.surface,
          shape: const StadiumBorder(),
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            spacing: AppSpacing.xs,
            children: [
              for (final story in stories.take(3)) _buildThumbnail(story),
              Icon(Icons.play_arrow, color: theme.colorScheme.tertiary),
              Text('Истории гостей', style: theme.textTheme.labelLarge),
              const SizedBox(width: AppSpacing.s),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildThumbnail(Story story) {
    return ClipOval(
      child: SizedBox(
        width: storyThumbnailSize,
        height: storyThumbnailSize,
        child: StoryImage(story: story, iconSize: storyThumbnailSize / 2),
      ),
    );
  }
}
