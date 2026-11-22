import 'package:korochka/data/loyalty.dart';
import 'package:korochka/theme.dart';
import 'package:korochka/widgets/glass_panel.dart';
import 'package:material_ui/material_ui.dart';

const double loyaltyPlaceSize = 40;

class LoyaltyCardView extends StatelessWidget {
  const LoyaltyCardView({super.key, required this.card});

  final LoyaltyCard card;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return GlassPanel(
      key: const Key('loyalty_card'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.m,
        children: [
          Row(
            children: [
              Expanded(child: Text('Карта гостя', style: text.titleLarge)),
              Text('${card.stamps} / $stampsPerGift', style: text.titleLarge),
            ],
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (var place = 0; place < stampsPerGift; place++)
                _buildPlace(context, place < card.stamps),
            ],
          ),
          Text(buildLoyaltyMessage(card)),
        ],
      ),
    );
  }

  Widget _buildPlace(BuildContext context, bool isStamped) {
    final scheme = Theme.of(context).colorScheme;
    if (isStamped) {
      return Image.asset(
        'assets/images/glass_token.png',
        width: loyaltyPlaceSize,
        height: loyaltyPlaceSize,
        errorBuilder: (context, error, stackTrace) {
          return Icon(
            Icons.bakery_dining,
            size: loyaltyPlaceSize,
            color: scheme.tertiary,
          );
        },
      );
    }
    final plate = scheme.surfaceContainerLowest;
    return Container(
      width: loyaltyPlaceSize,
      height: loyaltyPlaceSize,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: plate.withValues(alpha: glassOpacity),
        border: Border.all(color: plate.withValues(alpha: glassRimOpacity)),
      ),
    );
  }
}
