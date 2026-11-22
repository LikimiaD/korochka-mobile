import 'package:korochka/models/product.dart';
import 'package:korochka/theme.dart';
import 'package:material_ui/material_ui.dart';

class ProductImage extends StatelessWidget {
  const ProductImage({super.key, required this.product, required this.size});

  final Product product;
  final double size;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final plate = scheme.surfaceBright;
    return Container(
      width: size,
      height: size,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: plate,
        borderRadius: BorderRadius.circular(AppRadius.photo),
      ),
      child: ColorFiltered(
        colorFilter: ColorFilter.mode(plate, BlendMode.multiply),
        child: Image.asset(
          'assets/images/product_${product.id}.jpg',
          fit: BoxFit.contain,
          color: product.isAvailable ? null : Colors.grey,
          colorBlendMode: BlendMode.saturation,
          errorBuilder: (context, error, stackTrace) {
            return Icon(
              _findCategoryIcon(),
              size: size / 2,
              color: scheme.onSurfaceVariant,
            );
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
