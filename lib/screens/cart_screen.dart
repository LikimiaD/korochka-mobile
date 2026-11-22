import 'package:korochka/data/bakery_store.dart';
import 'package:korochka/format/price.dart';
import 'package:korochka/models/cart_item.dart';
import 'package:korochka/models/order.dart';
import 'package:korochka/screens/checkout_screen.dart';
import 'package:korochka/theme.dart';
import 'package:korochka/widgets/app_illustration.dart';
import 'package:korochka/widgets/glass_panel.dart';
import 'package:korochka/widgets/glow_background.dart';
import 'package:korochka/widgets/product_image.dart';
import 'package:korochka/widgets/quantity_stepper.dart';
import 'package:material_ui/material_ui.dart';

const double cartPhotoSize = 96;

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
        if (store.cart.isEmpty) {
          return GlowBackground(
            glow: Alignment.center,
            child: SafeArea(child: _buildEmptyCart(context)),
          );
        }
        final cart = SafeArea(child: _buildCart(context));
        if (store.cartHasUnavailable) {
          return cart;
        }
        return GlowBackground(glow: const Alignment(0, 0.7), child: cart);
      },
    );
  }

  Widget _buildEmptyCart(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const AppIllustration(
            name: 'glass_bag',
            fallbackIcon: Icons.shopping_bag_outlined,
          ),
          const SizedBox(height: AppSpacing.l),
          Text('Корзина пуста', style: text.titleLarge),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Загляните в каталог — там свежая выпечка',
            style: text.bodySmall,
          ),
        ],
      ),
    );
  }

  Widget _buildCart(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.l),
            children: [
              for (final item in store.cart) _buildItemCard(context, item),
            ],
          ),
        ),
        _buildSummary(context),
      ],
    );
  }

  Widget _buildItemCard(BuildContext context, CartItem item) {
    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.m),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.m),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppSpacing.m,
          children: [
            ProductImage(product: item.product, size: cartPhotoSize),
            Expanded(child: _buildItemDetails(context, item)),
          ],
        ),
      ),
    );
  }

  Widget _buildItemDetails(BuildContext context, CartItem item) {
    final theme = Theme.of(context);
    final productId = item.product.id;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Text(
                item.product.name,
                style: theme.textTheme.titleMedium,
              ),
            ),
            IconButton(
              key: Key('cart_remove_$productId'),
              onPressed: () => store.removeCartItem(productId),
              icon: const Icon(Icons.close),
            ),
          ],
        ),
        Text(
          '${formatPrice(item.product.price)} за шт.',
          style: theme.textTheme.bodySmall,
        ),
        if (!item.product.isAvailable)
          Text(
            'Нет в наличии — удалите из корзины',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.error,
            ),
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
            Text(formatPrice(item.total), style: theme.textTheme.titleSmall),
          ],
        ),
      ],
    );
  }

  Widget _buildSummary(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.l,
        0,
        AppSpacing.l,
        AppSpacing.s,
      ),
      child: GlassPanel(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.m,
          children: [
            Text(
              'Итого: ${formatPrice(store.cartTotal)}',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            FilledButton(
              key: const Key('checkout_button'),
              onPressed: store.cartHasUnavailable
                  ? null
                  : () => _openCheckout(context),
              child: const Text('Оформить заказ'),
            ),
          ],
        ),
      ),
    );
  }
}
