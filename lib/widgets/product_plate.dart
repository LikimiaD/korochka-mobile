import 'package:korochka/format/price.dart';
import 'package:korochka/format/rating.dart';
import 'package:korochka/models/product.dart';
import 'package:korochka/theme.dart';
import 'package:korochka/widgets/product_image.dart';
import 'package:material_ui/material_ui.dart';

const double plateHeight = 248;
const double platePhotoHeight = 96;

class ProductPlate extends StatelessWidget {
  const ProductPlate({
    super.key,
    required this.product,
    required this.onTap,
    required this.onAdd,
    this.rating,
  });

  final Product product;
  final VoidCallback onTap;
  final VoidCallback onAdd;
  final double? rating;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.m),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildPhoto(context),
              const SizedBox(height: AppSpacing.s),
              Text(
                product.name,
                style: text.titleMedium,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              Text(product.weight, style: text.bodySmall),
              const Spacer(),
              _buildBottomRow(text),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPhoto(BuildContext context) {
    final theme = Theme.of(context);
    final rating = this.rating;
    return SizedBox(
      width: double.infinity,
      height: platePhotoHeight,
      child: Stack(
        fit: StackFit.expand,
        children: [
          ProductImage(product: product, size: platePhotoHeight),
          if (rating != null && product.isAvailable)
            Align(
              alignment: Alignment.topLeft,
              child: Chip(
                avatar: Icon(Icons.star, color: theme.colorScheme.tertiary),
                label: Text(formatRating(rating)),
                labelStyle: theme.textTheme.bodyMedium,
                backgroundColor: theme.colorScheme.surface,
                padding: EdgeInsets.zero,
                visualDensity: VisualDensity.compact,
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildBottomRow(TextTheme text) {
    if (!product.isAvailable) {
      return Text('Нет в наличии', style: text.bodySmall);
    }
    return Row(
      children: [
        Expanded(
          child: Text(formatPrice(product.price), style: text.titleSmall),
        ),
        IconButton.filled(
          key: Key('add_${product.id}'),
          onPressed: onAdd,
          icon: const Icon(Icons.add),
        ),
      ],
    );
  }
}
