import 'package:korochka/data/bakery_store.dart';
import 'package:korochka/format/price.dart';
import 'package:korochka/models/product.dart';
import 'package:korochka/theme.dart';
import 'package:korochka/widgets/product_image.dart';
import 'package:material_ui/material_ui.dart';

const double stockPhotoSize = 40;

class StockScreen extends StatelessWidget {
  const StockScreen({super.key, required this.store});

  final BakeryStore store;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, child) {
        return ListView(
          padding: const EdgeInsets.all(AppSpacing.l),
          children: [
            for (final category in ProductCategory.values)
              _buildCategory(context, category),
          ],
        );
      },
    );
  }

  Widget _buildCategory(BuildContext context, ProductCategory category) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.m),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.l,
              AppSpacing.l,
              AppSpacing.l,
              AppSpacing.xs,
            ),
            child: Text(category.title, style: theme.textTheme.titleLarge),
          ),
          for (final product in store.listProducts(category))
            SwitchListTile(
              key: Key('stock_switch_${product.id}'),
              secondary: ProductImage(product: product, size: stockPhotoSize),
              title: Text(product.name),
              subtitle: Text(formatPrice(product.price)),
              value: product.isAvailable,
              activeTrackColor: theme.colorScheme.tertiary,
              onChanged: (isAvailable) {
                store.setProductAvailability(product.id, isAvailable);
              },
            ),
        ],
      ),
    );
  }
}
