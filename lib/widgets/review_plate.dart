import 'package:korochka/format/datetime.dart';
import 'package:korochka/models/review.dart';
import 'package:korochka/theme.dart';
import 'package:korochka/widgets/rating_stars.dart';
import 'package:material_ui/material_ui.dart';

class ReviewPlate extends StatelessWidget {
  const ReviewPlate({super.key, required this.review});

  final Review review;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.m),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.l),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppSpacing.m,
          children: [
            _buildHeader(context),
            Text(review.text, style: Theme.of(context).textTheme.bodyLarge),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final theme = Theme.of(context);
    final text = theme.textTheme;
    return Row(
      spacing: AppSpacing.m,
      children: [
        CircleAvatar(
          backgroundColor: theme.colorScheme.surface,
          child: Text(review.authorName[0], style: text.titleSmall),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                spacing: AppSpacing.s,
                children: [
                  Expanded(
                    child: Text(
                      review.authorName,
                      style: text.titleMedium,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Text(formatDate(review.createdAt), style: text.bodySmall),
                ],
              ),
              RatingStars(rating: review.rating),
            ],
          ),
        ),
      ],
    );
  }
}
