import 'package:korochka/data/bakery_store.dart';
import 'package:korochka/models/product.dart';
import 'package:korochka/models/story.dart';
import 'package:korochka/theme.dart';
import 'package:korochka/widgets/product_capsule.dart';
import 'package:korochka/widgets/story_image.dart';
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

  @override
  void initState() {
    super.initState();
    _index = widget.initialIndex;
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
    setState(() {
      _index++;
    });
  }

  void _showPrevious() {
    if (_index == 0) {
      return;
    }
    setState(() {
      _index--;
    });
  }

  void _addCartItem() {
    widget.store.addCartItem(widget.product);
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Добавлено в корзину')));
  }

  @override
  Widget build(BuildContext context) {
    final story = widget.stories[_index];
    final text = Theme.of(context).textTheme;
    return Scaffold(
      backgroundColor: Colors.black,
      extendBody: true,
      body: Stack(
        fit: StackFit.expand,
        children: [
          StoryImage(story: story, iconSize: 64),
          _buildTapZones(),
          SafeArea(
            minimum: const EdgeInsets.all(AppSpacing.l),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSpacing.m,
              children: [
                _buildProgress(),
                _buildAuthor(story),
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
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(seconds: storySeconds),
      onEnd: _showNext,
      builder: (context, value, child) => _buildBarLine(value),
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

  Widget _buildAuthor(Story story) {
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
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.close),
          color: Colors.white,
        ),
      ],
    );
  }
}
