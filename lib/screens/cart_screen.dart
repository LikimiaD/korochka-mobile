import 'package:korochka/data/bakery_store.dart';
import 'package:korochka/format/price.dart';
import 'package:korochka/models/cart_item.dart';
import 'package:korochka/models/order.dart';
import 'package:korochka/screens/checkout_screen.dart';
import 'package:korochka/theme.dart';
import 'package:korochka/widgets/app_illustration.dart';
import 'package:korochka/widgets/product_image.dart';
import 'package:korochka/widgets/quantity_stepper.dart';
import 'package:material_ui/material_ui.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({
    super.key,
    required this.store,
    required this.onOrderPlaced,
  });

  final BakeryStore store;
  final VoidCallback onOrderPlaced;

  Future<void> _openCheckout(BuildContext context) async {
    final order = await Navigator.push<Order>(
      context,
      MaterialPageRoute(builder: (context) => CheckoutScreen(store: store)),
    );
    if (order != null) {
      onOrderPlaced();
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, child) {
        final cart = store.cart;
        if (cart.isEmpty) {
          return _buildEmptyCart();
        }
        return Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(AppSpacing.l),
                children: [for (final item in cart) _buildItemCard(item)],
              ),
            ),
            _buildSummary(context),
          ],
        );
      },
    );
  }

  Widget _buildEmptyCart() {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppIllustration(
            name: 'empty_cart',
            fallbackIcon: Icons.shopping_bag_outlined,
          ),
          SizedBox(height: AppSpacing.l),
          Text('Корзина пуста', style: AppTextStyles.sectionTitle),
          SizedBox(height: AppSpacing.xs),
          Text(
            'Загляните в каталог — там свежая выпечка',
            style: AppTextStyles.caption,
          ),
        ],
      ),
    );
  }

  Widget _buildItemCard(CartItem item) {
    return Card.outlined(
      margin: const EdgeInsets.only(bottom: AppSpacing.s),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.m),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ProductImage(product: item.product, size: 56),
            const SizedBox(width: AppSpacing.m),
            Expanded(child: _buildItemDetails(item)),
          ],
        ),
      ),
    );
  }

  Widget _buildItemDetails(CartItem item) {
    final productId = item.product.id;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: Text(item.product.name)),
            IconButton(
              key: Key('cart_remove_$productId'),
              onPressed: () => store.removeCartItem(productId),
              icon: const Icon(Icons.close),
            ),
          ],
        ),
        Text(
          '${formatPrice(item.product.price)} за шт.',
          style: AppTextStyles.caption,
        ),
        if (!item.product.isAvailable)
          Text(
            'Нет в наличии — удалите из корзины',
            style: AppTextStyles.caption.copyWith(color: AppColors.error),
          ),
        const SizedBox(height: AppSpacing.s),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            QuantityStepper(
              quantity: item.quantity,
              onMinus: () => store.changeCartQuantity(productId, -1),
              onPlus: () => store.changeCartQuantity(productId, 1),
              minusKey: Key('cart_minus_$productId'),
              plusKey: Key('cart_plus_$productId'),
            ),
            Text(formatPrice(item.total), style: AppTextStyles.price),
          ],
        ),
      ],
    );
  }

  Widget _buildSummary(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.l),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Итого: ${formatPrice(store.cartTotal)}',
            style: AppTextStyles.price,
          ),
          const SizedBox(height: AppSpacing.m),
          FilledButton(
            key: const Key('checkout_button'),
            onPressed: store.cartHasUnavailable
                ? null
                : () => _openCheckout(context),
            child: const Text('Оформить заказ'),
          ),
        ],
      ),
    );
  }
}
