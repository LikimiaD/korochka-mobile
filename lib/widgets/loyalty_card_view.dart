import 'package:korochka/data/loyalty.dart';
import 'package:korochka/theme.dart';
import 'package:material_ui/material_ui.dart';

class LoyaltyCardView extends StatelessWidget {
  const LoyaltyCardView({super.key, required this.card});

  final LoyaltyCard card;

  @override
  Widget build(BuildContext context) {
    return Card.outlined(
      key: const Key('loyalty_card'),
      margin: const EdgeInsets.only(bottom: AppSpacing.l),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.l),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppSpacing.m,
          children: [
            Row(
              children: [
                const Expanded(
                  child: Text('Карта гостя', style: AppTextStyles.sectionTitle),
                ),
                Text(
                  '${card.stamps} / $stampsPerGift',
                  style: AppTextStyles.price,
                ),
              ],
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                for (var place = 0; place < stampsPerGift; place++)
                  _buildPlace(place < card.stamps),
              ],
            ),
            Text(buildLoyaltyMessage(card), style: AppTextStyles.caption),
          ],
        ),
      ),
    );
  }

  Widget _buildPlace(bool isStamped) {
    if (isStamped) {
      return Image.asset(
        'assets/images/stamp.png',
        width: 40,
        height: 40,
        errorBuilder: (context, error, stackTrace) {
          return const Icon(
            Icons.bakery_dining,
            size: 40,
            color: AppColors.accent,
          );
        },
      );
    }
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.outline),
      ),
    );
  }
}
