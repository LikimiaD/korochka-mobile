import 'package:korochka/data/bakery_store.dart';
import 'package:korochka/format/price.dart';
import 'package:korochka/models/product.dart';
import 'package:korochka/theme.dart';
import 'package:material_ui/material_ui.dart';

class StockScreen extends StatelessWidget {
  const StockScreen({super.key, required this.store});

  final BakeryStore store;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, child) {
        return ListView(
          children: [
            for (final category in ProductCategory.values)
              ..._buildCategory(category),
          ],
        );
      },
    );
  }

  List<Widget> _buildCategory(ProductCategory category) {
    return [
      Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.l,
          AppSpacing.l,
          AppSpacing.l,
          AppSpacing.xs,
        ),
        child: Text(category.title, style: AppTextStyles.sectionTitle),
      ),
      for (final product in store.listProducts(category))
        SwitchListTile(
          key: Key('stock_switch_${product.id}'),
          title: Text('${product.name} · ${formatPrice(product.price)}'),
          value: product.isAvailable,
          onChanged: (isAvailable) {
            store.setProductAvailability(product.id, isAvailable);
          },
        ),
    ];
  }
}
