import 'package:korochka/data/bakery_store.dart';
import 'package:korochka/data/pickup_slots.dart';
import 'package:korochka/models/product.dart';
import 'package:korochka/screens/product_screen.dart';
import 'package:korochka/theme.dart';
import 'package:korochka/widgets/glow_background.dart';
import 'package:korochka/widgets/oven_card.dart';
import 'package:korochka/widgets/product_plate.dart';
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
      MaterialPageRoute<void>(
        builder: (context) =>
            ProductScreen(store: widget.store, product: product),
      ),
    );
  }

  void _addCartItem(Product product) {
    final result = widget.store.addCartItem(product);
    if (result == CartAddResult.added) {
      return;
    }
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(result.message)));
  }

  @override
  Widget build(BuildContext context) {
    return GlowBackground(
      glow: const Alignment(0, -0.7),
      child: SafeArea(
        bottom: false,
        child: ListenableBuilder(
          listenable: widget.store,
          builder: (context, child) => _buildPage(context),
        ),
      ),
    );
  }

  Widget _buildPage(BuildContext context) {
    final barHeight = MediaQuery.paddingOf(context).bottom;
    return ListView(
      padding: EdgeInsets.only(bottom: barHeight + AppSpacing.l),
      children: [
        _buildHeader(),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.l),
          child: OvenCard(store: widget.store, onOpen: _openProduct),
        ),
        const SizedBox(height: AppSpacing.l),
        _buildChips(),
        const SizedBox(height: AppSpacing.m),
        _buildGrid(),
      ],
    );
  }

  Widget _buildHeader() {
    final theme = Theme.of(context);
    var hours = 'Откроемся в $openingHour:00';
    if (isBakeryOpen(widget.store.now)) {
      hours = 'Открыто до $closingHour:00';
    }
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.l),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: AppSpacing.s,
        children: [
          Text('Корочка', style: theme.textTheme.headlineMedium),
          Chip(
            avatar: Icon(
              Icons.circle,
              size: 10,
              color: theme.colorScheme.tertiary,
            ),
            label: Text(hours),
            labelStyle: theme.textTheme.bodyMedium,
            padding: EdgeInsets.zero,
            visualDensity: VisualDensity.compact,
          ),
        ],
      ),
    );
  }

  Widget _buildChips() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.l),
      child: Row(
        spacing: AppSpacing.s,
        children: [
          _buildChip('Все', null),
          for (final category in ProductCategory.values)
            _buildChip(category.title, category),
        ],
      ),
    );
  }

  Widget _buildChip(String title, ProductCategory? category) {
    return ChoiceChip(
      label: Text(title),
      selected: _category == category,
      onSelected: (selected) {
        setState(() {
          _category = category;
        });
      },
    );
  }

  Widget _buildGrid() {
    final products = widget.store.listProducts(_category);
    return GridView(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.l),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisExtent: plateHeight,
        mainAxisSpacing: AppSpacing.m,
        crossAxisSpacing: AppSpacing.m,
      ),
      children: [
        for (final product in products)
          ProductPlate(
            key: Key('product_${product.id}'),
            product: product,
            rating: widget.store.getProductRating(product.id),
            onTap: () => _openProduct(product),
            onAdd: () => _addCartItem(product),
          ),
      ],
    );
  }
}
