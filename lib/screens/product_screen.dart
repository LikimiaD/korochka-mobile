import 'package:korochka/data/bake_schedule.dart';
import 'package:korochka/data/bakery_store.dart';
import 'package:korochka/format/datetime.dart';
import 'package:korochka/format/price.dart';
import 'package:korochka/models/cart_item.dart';
import 'package:korochka/models/product.dart';
import 'package:korochka/screens/reviews_screen.dart';
import 'package:korochka/screens/story_screen.dart';
import 'package:korochka/theme.dart';
import 'package:korochka/widgets/glass_icon_button.dart';
import 'package:korochka/widgets/glass_panel.dart';
import 'package:korochka/widgets/glow_background.dart';
import 'package:korochka/widgets/product_gallery.dart';
import 'package:korochka/widgets/quantity_stepper.dart';
import 'package:korochka/widgets/rating_line.dart';
import 'package:korochka/widgets/reviews_preview.dart';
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
    final result = widget.store.addCartItem(
      widget.product,
      quantity: _quantity,
    );
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(result.message)));
    if (result != CartAddResult.unavailable) {
      Navigator.pop(context);
    }
  }

  void _openReviews() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            ReviewsScreen(store: widget.store, product: widget.product),
      ),
    );
  }

  void _openStory(int index) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => StoryScreen(
          store: widget.store,
          product: widget.product,
          stories: widget.store.listStories(widget.product.id),
          initialIndex: index,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        leading: Center(
          child: GlassIconButton(
            icon: Icons.arrow_back_ios_new,
            tooltip: 'Назад',
            onPressed: () => Navigator.pop(context),
          ),
        ),
      ),
      body: GlowBackground(
        glow: const Alignment(0, -0.8),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.l),
          child: ListenableBuilder(
            listenable: widget.store,
            builder: (context, child) => ListView(children: _buildDetails()),
          ),
        ),
      ),
      bottomNavigationBar: _buildBottomBar(),
    );
  }

  List<Widget> _buildDetails() {
    final product = widget.product;
    final text = Theme.of(context).textTheme;
    final reviews = widget.store.listReviews(product.id);
    return [
      ProductGallery(
        product: product,
        stories: widget.store.listStories(product.id),
        onOpenStory: _openStory,
      ),
      const SizedBox(height: AppSpacing.l),
      Text(product.name, style: text.headlineSmall),
      const SizedBox(height: AppSpacing.xs),
      RatingLine(
        rating: widget.store.getProductRating(product.id),
        reviewCount: reviews.length,
        weight: product.weight,
        onOpen: _openReviews,
      ),
      const SizedBox(height: AppSpacing.s),
      Text(formatPrice(product.price), style: text.displaySmall),
      _buildFreshBatch(),
      const SizedBox(height: AppSpacing.m),
      Text(product.description, style: text.bodyLarge),
      const SizedBox(height: AppSpacing.l),
      if (!product.isAvailable) Text('Нет в наличии', style: text.bodySmall),
      ReviewsPreview(reviews: reviews, onOpen: _openReviews),
    ];
  }

  Widget _buildFreshBatch() {
    final theme = Theme.of(context);
    final now = widget.store.now;
    final bakeTime = findNextBakeTime(widget.product.category, now);
    if (bakeTime == null) {
      return const SizedBox.shrink();
    }
    return Align(
      alignment: Alignment.centerLeft,
      child: Chip(
        avatar: Icon(Icons.circle, size: 10, color: theme.colorScheme.tertiary),
        label: Text('Свежая партия: ${formatPickup(bakeTime, now)}'),
        labelStyle: theme.textTheme.bodyMedium,
        padding: EdgeInsets.zero,
        visualDensity: VisualDensity.compact,
      ),
    );
  }

  Widget? _buildBottomBar() {
    if (!widget.product.isAvailable) {
      return null;
    }
    final total = formatPrice(widget.product.price * _quantity);
    final addButton = FilledButton(
      key: const Key('add_to_cart'),
      onPressed: _addCartItem,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text('В корзину · $total'),
      ),
    );
    return SafeArea(
      minimum: const EdgeInsets.fromLTRB(
        AppSpacing.l,
        0,
        AppSpacing.l,
        AppSpacing.s,
      ),
      child: GlassPanel(
        padding: const EdgeInsets.all(AppSpacing.s),
        radius: AppRadius.bar,
        child: Row(
          spacing: AppSpacing.s,
          children: [
            QuantityStepper(
              quantity: _quantity,
              onMinus: () => _changeQuantity(-1),
              onPlus: () => _changeQuantity(1),
              minusKey: const Key('qty_minus'),
              plusKey: const Key('qty_plus'),
            ),
            Expanded(child: addButton),
          ],
        ),
      ),
    );
  }
}
