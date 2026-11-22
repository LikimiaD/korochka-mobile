import 'package:korochka/models/product.dart';
import 'package:korochka/theme.dart';
import 'package:material_ui/material_ui.dart';

class ProductImage extends StatelessWidget {
  const ProductImage({super.key, required this.product, required this.size});

  final Product product;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border.all(color: AppColors.outline),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Image.asset(
        'assets/images/product_${product.id}.jpg',
        fit: BoxFit.contain,
        errorBuilder: (context, error, stackTrace) {
          return Icon(
            _findCategoryIcon(),
            size: size / 2,
            color: AppColors.textMuted,
          );
        },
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
