import 'package:korochka/format/price.dart';
import 'package:korochka/models/product.dart';
import 'package:korochka/theme.dart';
import 'package:korochka/widgets/glass_panel.dart';
import 'package:korochka/widgets/product_image.dart';
import 'package:material_ui/material_ui.dart';

const double capsulePhotoSize = 48;

class ProductCapsule extends StatelessWidget {
  const ProductCapsule({super.key, required this.product, required this.onAdd});

  final Product product;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return GlassPanel(
      padding: const EdgeInsets.all(AppSpacing.s),
      radius: AppRadius.bar,
      child: Row(
        spacing: AppSpacing.m,
        children: [
          ProductImage(product: product, size: capsulePhotoSize),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.name,
                  style: text.titleMedium,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(formatPrice(product.price), style: text.titleSmall),
              ],
            ),
          ),
          if (product.isAvailable)
            IconButton.filled(
              key: const Key('story_add'),
              onPressed: onAdd,
              icon: const Icon(Icons.add),
            ),
        ],
      ),
    );
  }
}
