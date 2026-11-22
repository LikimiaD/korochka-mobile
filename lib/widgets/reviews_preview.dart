import 'package:korochka/models/review.dart';
import 'package:korochka/widgets/review_plate.dart';
import 'package:material_ui/material_ui.dart';

class ReviewsPreview extends StatelessWidget {
  const ReviewsPreview({
    super.key,
    required this.reviews,
    required this.onOpen,
  });

  final List<Review> reviews;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: Text('Отзывы', style: text.titleLarge)),
            TextButton(
              key: const Key('all_reviews'),
              onPressed: onOpen,
              child: const Text('Все'),
            ),
          ],
        ),
        if (reviews.isEmpty) Text('Отзывов пока нет', style: text.bodySmall),
        for (final review in reviews.take(2)) ReviewPlate(review: review),
      ],
    );
  }
}
