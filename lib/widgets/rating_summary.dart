import 'package:korochka/format/plural.dart';
import 'package:korochka/format/rating.dart';
import 'package:korochka/models/review.dart';
import 'package:korochka/theme.dart';
import 'package:korochka/widgets/glass_panel.dart';
import 'package:korochka/widgets/rating_stars.dart';
import 'package:material_ui/material_ui.dart';

class RatingSummary extends StatelessWidget {
  const RatingSummary({super.key, required this.rating, required this.reviews});

  final double rating;
  final List<Review> reviews;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final count = reviews.length;
    return GlassPanel(
      child: Row(
        spacing: AppSpacing.l,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(formatRating(rating), style: text.displaySmall),
              RatingStars(rating: rating.round()),
              Text('$count ${pluralizeReviews(count)}', style: text.bodySmall),
            ],
          ),
          Expanded(
            child: Column(
              spacing: AppSpacing.xs,
              children: [
                for (var stars = 5; stars >= 1; stars--)
                  _buildBar(context, stars),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBar(BuildContext context, int stars) {
    final theme = Theme.of(context);
    final count = reviews.where((review) => review.rating == stars).length;
    return Row(
      spacing: AppSpacing.xs,
      children: [
        Text('$stars', style: theme.textTheme.bodySmall),
        Icon(Icons.star, size: 14, color: theme.colorScheme.onSurfaceVariant),
        Expanded(
          child: LinearProgressIndicator(
            value: count / reviews.length,
            minHeight: 8,
            borderRadius: BorderRadius.circular(4),
            color: theme.colorScheme.tertiary,
            backgroundColor: theme.colorScheme.surfaceContainerLowest,
          ),
        ),
      ],
    );
  }
}
