import 'package:korochka/data/bakery_store.dart';
import 'package:korochka/format/price.dart';
import 'package:korochka/models/cart_item.dart';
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
  const CartScreen({super.key, required this.store});

  final BakeryStore store;

  void _openCheckout(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (context) => CheckoutScreen(store: store),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, child) {
        final page = SafeArea(child: _buildPage(context));
        if (store.cartHasUnavailable) {
          return page;
        }
        var glow = const Alignment(0, 0.7);
        if (store.cart.isEmpty) {
          glow = Alignment.center;
        }
        return GlowBackground(glow: glow, child: page);
      },
    );
  }

  Widget _buildPage(BuildContext context) {
    final isEmpty = store.cart.isEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.all(AppSpacing.l),
          child: Text(
            'Корзина',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
        ),
        Expanded(
          child: isEmpty ? _buildEmptyCart(context) : _buildItems(context),
        ),
        if (!isEmpty) _buildSummary(context),
      ],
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

  Widget _buildItems(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.l),
      children: [for (final item in store.cart) _buildItemCard(context, item)],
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
