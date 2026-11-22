import 'package:korochka/format/plural.dart';
import 'package:korochka/format/rating.dart';
import 'package:korochka/theme.dart';
import 'package:material_ui/material_ui.dart';

class RatingLine extends StatelessWidget {
  const RatingLine({
    super.key,
    required this.rating,
    required this.reviewCount,
    required this.weight,
    required this.onOpen,
  });

  final double? rating;
  final int reviewCount;
  final String weight;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final rating = this.rating;
    if (rating == null) {
      return Text(weight, style: theme.textTheme.bodySmall);
    }
    return Wrap(
      spacing: AppSpacing.xs,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Icon(Icons.star, size: 18, color: theme.colorScheme.tertiary),
        Text(formatRating(rating), style: theme.textTheme.labelLarge),
        TextButton(
          key: const Key('open_reviews'),
          onPressed: onOpen,
          child: Text('$reviewCount ${pluralizeReviews(reviewCount)}'),
        ),
        Text(weight, style: theme.textTheme.bodySmall),
      ],
    );
  }
}
