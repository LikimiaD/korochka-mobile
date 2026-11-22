import 'package:korochka/data/bake_schedule.dart';
import 'package:korochka/data/bakery_store.dart';
import 'package:korochka/format/datetime.dart';
import 'package:korochka/format/price.dart';
import 'package:korochka/models/product.dart';
import 'package:korochka/theme.dart';
import 'package:korochka/widgets/product_image.dart';
import 'package:korochka/widgets/quantity_stepper.dart';
import 'package:material_ui/material_ui.dart';

class ProductScreen extends StatefulWidget {
  const ProductScreen({super.key, required this.store, required this.product});

  final BakeryStore store;
  final Product product;

  @override
  State<ProductScreen> createState() => _ProductScreenState();
}

class _ProductScreenState extends State<ProductScreen> {
  int _quantity = 1;

  void _changeQuantity(int delta) {
    final quantity = _quantity + delta;
    if (quantity < 1 || quantity > maxQuantityPerItem) {
      return;
    }
    setState(() {
      _quantity = quantity;
    });
  }

  void _addCartItem() {
    widget.store.addCartItem(widget.product, quantity: _quantity);
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Добавлено в корзину')));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    final now = widget.store.now;
    final bakeTime = findNextBakeTime(product.category, now);
    return Scaffold(
      appBar: AppBar(),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.l),
        children: [
          SizedBox(
            width: double.infinity,
            height: 240,
            child: ProductImage(product: product, size: 240),
          ),
          const SizedBox(height: AppSpacing.l),
          Text(product.name, style: AppTextStyles.screenTitle),
          const SizedBox(height: AppSpacing.xs),
          Text(product.weight, style: AppTextStyles.caption),
          const SizedBox(height: AppSpacing.s),
          Text(formatPrice(product.price), style: AppTextStyles.price),
          if (bakeTime != null)
            Text(
              'Свежая партия: ${formatPickup(bakeTime, now)}',
              style: AppTextStyles.caption,
            ),
          const SizedBox(height: AppSpacing.m),
          Text(product.description),
          const SizedBox(height: AppSpacing.xl),
          _buildQuantityRow(),
        ],
      ),
      bottomNavigationBar: _buildAddButton(),
    );
  }

  Widget _buildQuantityRow() {
    if (!widget.product.isAvailable) {
      return const Text('Нет в наличии', style: AppTextStyles.caption);
    }
    return Row(
      children: [
        const Expanded(child: Text('Количество')),
        QuantityStepper(
          quantity: _quantity,
          onMinus: () => _changeQuantity(-1),
          onPlus: () => _changeQuantity(1),
          minusKey: const Key('qty_minus'),
          plusKey: const Key('qty_plus'),
        ),
      ],
    );
  }

  Widget? _buildAddButton() {
    if (!widget.product.isAvailable) {
      return null;
    }
    final total = formatPrice(widget.product.price * _quantity);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.l),
        child: FilledButton(
          key: const Key('add_to_cart'),
          onPressed: _addCartItem,
          child: Text('В корзину · $total'),
        ),
      ),
    );
  }
}
