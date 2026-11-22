import 'package:korochka/data/bakery_store.dart';
import 'package:korochka/format/price.dart';
import 'package:korochka/models/product.dart';
import 'package:korochka/screens/product_screen.dart';
import 'package:korochka/theme.dart';
import 'package:korochka/widgets/product_image.dart';
import 'package:material_ui/material_ui.dart';

class CatalogScreen extends StatefulWidget {
  const CatalogScreen({super.key, required this.store});

  final BakeryStore store;

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  ProductCategory? _category;

  void _openProduct(Product product) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            ProductScreen(store: widget.store, product: product),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.store,
      builder: (context, child) {
        final products = widget.store.listProducts(_category);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildChips(),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(AppSpacing.l),
                children: [
                  for (final product in products) _buildProductCard(product),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildChips() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.l),
      child: Row(
        children: [
          _buildChip('Все', null),
          for (final category in ProductCategory.values)
            _buildChip(category.title, category),
        ],
      ),
    );
  }

  Widget _buildChip(String title, ProductCategory? category) {
    return Padding(
      padding: const EdgeInsets.only(right: AppSpacing.s),
      child: ChoiceChip(
        label: Text(title),
        selected: _category == category,
        onSelected: (selected) {
          setState(() {
            _category = category;
          });
        },
      ),
    );
  }

  Widget _buildProductCard(Product product) {
    return Opacity(
      opacity: product.isAvailable ? 1 : 0.5,
      child: Card.outlined(
        margin: const EdgeInsets.only(bottom: AppSpacing.s),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => _openProduct(product),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.m),
            child: _buildProductRow(product),
          ),
        ),
      ),
    );
  }

  Widget _buildProductRow(Product product) {
    return Row(
      children: [
        ProductImage(product: product, size: 72),
        const SizedBox(width: AppSpacing.m),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(product.name),
              Text(product.weight, style: AppTextStyles.caption),
              const SizedBox(height: AppSpacing.xs),
              if (product.isAvailable)
                Text(formatPrice(product.price), style: AppTextStyles.price)
              else
                const Text('Нет в наличии', style: AppTextStyles.caption),
            ],
          ),
        ),
        if (product.isAvailable)
          IconButton.outlined(
            key: Key('add_${product.id}'),
            onPressed: () => widget.store.addCartItem(product),
            icon: const Icon(Icons.add),
          ),
      ],
    );
  }
}
