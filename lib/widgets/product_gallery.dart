import 'dart:ui';

import 'package:korochka/models/product.dart';
import 'package:korochka/models/story.dart';
import 'package:korochka/theme.dart';
import 'package:korochka/widgets/product_image.dart';
import 'package:korochka/widgets/stories_button.dart';
import 'package:korochka/widgets/story_image.dart';
import 'package:material_ui/material_ui.dart';

const double productPhotoHeight = 248;

class ProductGallery extends StatefulWidget {
  const ProductGallery({
    super.key,
    required this.product,
    required this.stories,
    required this.onOpenStory,
  });

  final Product product;
  final List<Story> stories;
  final ValueChanged<int> onOpenStory;

  @override
  State<ProductGallery> createState() => _ProductGalleryState();
}

class _ProductGalleryState extends State<ProductGallery> {
  int _page = 0;

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: AppSpacing.s,
      children: [
        Card(
          margin: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.sheet),
          ),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.l),
            child: SizedBox(
              width: double.infinity,
              height: productPhotoHeight,
              child: _buildPhoto(),
            ),
          ),
        ),
        if (widget.stories.isNotEmpty) _buildDots(),
      ],
    );
  }

  Widget _buildPhoto() {
    final stories = widget.stories;
    final photo = ProductImage(
      product: widget.product,
      size: productPhotoHeight,
    );
    if (stories.isEmpty) {
      return photo;
    }
    return Stack(
      fit: StackFit.expand,
      children: [
        PageView(
          scrollBehavior: ScrollConfiguration.of(context).copyWith(
            scrollbars: false,
            dragDevices: PointerDeviceKind.values.toSet(),
          ),
          onPageChanged: (page) => setState(() => _page = page),
          children: [
            photo,
            for (var index = 0; index < stories.length; index++)
              GestureDetector(
                onTap: () => widget.onOpenStory(index),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadius.photo),
                  child: StoryImage(story: stories[index], iconSize: 64),
                ),
              ),
          ],
        ),
        Align(
          alignment: Alignment.bottomLeft,
          child: StoriesButton(
            stories: stories,
            onTap: () => widget.onOpenStory(0),
          ),
        ),
      ],
    );
  }

  Widget _buildDots() {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      spacing: AppSpacing.s,
      children: [
        for (var page = 0; page <= widget.stories.length; page++)
          Icon(
            Icons.circle,
            key: Key('dot_$page'),
            size: 8,
            color: page == _page ? scheme.tertiary : scheme.outline,
          ),
      ],
    );
  }
}
