import 'package:korochka/models/product.dart';
import 'package:material_ui/material_ui.dart';

class ProductImage extends StatelessWidget {
  const ProductImage({super.key, required this.product, required this.size});

  final Product product;
  final double size;

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    return SizedBox(
      width: size,
      height: size,
      child: ColorFiltered(
        colorFilter: ColorFilter.saturation(product.isAvailable ? 1 : 0),
        child: Image.asset(
          'assets/images/product_${product.id}.webp',
          fit: BoxFit.contain,
          errorBuilder: (context, error, stackTrace) {
            return Icon(_findCategoryIcon(), size: size / 2, color: muted);
          },
        ),
      ),
    );
  }

  IconData _findCategoryIcon() {
    switch (product.category) {
      case ProductCategory.bread:
        return Icons.bakery_dining;
      case ProductCategory.pastry:
        return Icons.breakfast_dining;
      case ProductCategory.cakes:
        return Icons.cake;
      case ProductCategory.drinks:
        return Icons.local_cafe;
    }
  }
}
