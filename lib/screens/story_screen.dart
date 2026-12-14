import 'package:korochka/data/bakery_store.dart';
import 'package:korochka/models/product.dart';
import 'package:korochka/models/story.dart';
import 'package:korochka/theme.dart';
import 'package:korochka/widgets/product_capsule.dart';
import 'package:korochka/widgets/story_author.dart';
import 'package:korochka/widgets/story_image.dart';
import 'package:korochka/widgets/story_shade.dart';
import 'package:material_ui/material_ui.dart';

class StoryScreen extends StatefulWidget {
  const StoryScreen({
    super.key,
    required this.store,
    required this.product,
    required this.stories,
    this.initialIndex = 0,
  });

  final BakeryStore store;
  final Product product;
  final List<Story> stories;
  final int initialIndex;

  @override
  State<StoryScreen> createState() => _StoryScreenState();
}

class _StoryScreenState extends State<StoryScreen> {
  int _index = 0;
  bool _isPaused = false;
  double _progress = 0;
  Duration _remaining = storyDuration;

  @override
  void initState() {
    super.initState();
    _index = widget.initialIndex;
  }

  void _openStory(int index) {
    setState(() {
      _index = index;
      _isPaused = false;
      _progress = 0;
      _remaining = storyDuration;
    });
  }

  void _showNext() {
    final route = ModalRoute.of(context);
    if (route == null || !route.isCurrent) {
      return;
    }
    if (_index == widget.stories.length - 1) {
      Navigator.pop(context);
      return;
    }
    _openStory(_index + 1);
  }

  void _showPrevious() {
    if (_index == 0) {
      return;
    }
    _openStory(_index - 1);
  }

  void _pauseStory() {
    setState(() => _isPaused = true);
  }

  void _resumeStory() {
    setState(() {
      _isPaused = false;
      _remaining = storyDuration * (1 - _progress);
    });
  }

  void _closeStory(DragEndDetails details) {
    if (details.velocity.pixelsPerSecond.dy > 0) {
      Navigator.pop(context);
    }
  }

  void _addCartItem() {
    final result = widget.store.addCartItem(widget.product);
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(result.message)));
  }

  @override
  Widget build(BuildContext context) {
    final story = widget.stories[_index];
    final text = Theme.of(context).textTheme;
    return Scaffold(
      backgroundColor: Colors.black,
      extendBody: true,
      body: GestureDetector(
        onLongPress: _pauseStory,
        onLongPressUp: _resumeStory,
        onVerticalDragEnd: _closeStory,
        child: Stack(
          fit: StackFit.expand,
          children: [
            StoryImage(story: story, iconSize: 64),
            const StoryShade(),
            _buildTapZones(),
            SafeArea(
              minimum: const EdgeInsets.all(AppSpacing.l),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: AppSpacing.m,
                children: [
                  _buildProgress(),
                  StoryAuthor(
                    story: story,
                    onClose: () => Navigator.pop(context),
                  ),
                  const Spacer(),
                  Text(
                    story.caption,
                    style: text.headlineSmall?.copyWith(color: Colors.white),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(
          AppSpacing.l,
          AppSpacing.m,
          AppSpacing.l,
          AppSpacing.s,
        ),
        child: ProductCapsule(product: widget.product, onAdd: _addCartItem),
      ),
    );
  }

  Widget _buildTapZones() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: _showPrevious,
          ),
        ),
        Expanded(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: _showNext,
          ),
        ),
      ],
    );
  }

  Widget _buildProgress() {
    return Row(
      spacing: AppSpacing.xs,
      children: [
        for (var index = 0; index < widget.stories.length; index++)
          Expanded(child: _buildBar(index)),
      ],
    );
  }

  Widget _buildBar(int index) {
    if (index != _index) {
      return _buildBarLine(index < _index ? 1 : 0);
    }
    if (_isPaused) {
      return _buildBarLine(_progress);
    }
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: _progress, end: 1),
      duration: _remaining,
      onEnd: _showNext,
      builder: (context, value, child) {
        _progress = value;
        return _buildBarLine(value);
      },
    );
  }

  Widget _buildBarLine(double value) {
    return LinearProgressIndicator(
      value: value,
      minHeight: 3,
      borderRadius: BorderRadius.circular(2),
      color: Colors.white,
      backgroundColor: Colors.white30,
    );
  }
}
