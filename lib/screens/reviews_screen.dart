import 'package:korochka/data/bakery_store.dart';
import 'package:korochka/models/product.dart';
import 'package:korochka/screens/review_form_sheet.dart';
import 'package:korochka/theme.dart';
import 'package:korochka/widgets/app_illustration.dart';
import 'package:korochka/widgets/glass_icon_button.dart';
import 'package:korochka/widgets/glass_panel.dart';
import 'package:korochka/widgets/glow_background.dart';
import 'package:korochka/widgets/rating_summary.dart';
import 'package:korochka/widgets/review_plate.dart';
import 'package:material_ui/material_ui.dart';

class ReviewsScreen extends StatelessWidget {
  const ReviewsScreen({super.key, required this.store, required this.product});

  final BakeryStore store;
  final Product product;

  void _openForm(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (context) => ReviewFormSheet(store: store, product: product),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, child) => Scaffold(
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
          title: _buildTitle(context),
        ),
        body: _buildBody(context),
        bottomNavigationBar: _buildBottomBar(context),
      ),
    );
  }

  Widget _buildTitle(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Отзывы'),
        Text(
          product.name,
          style: Theme.of(context).textTheme.bodySmall,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }

  Widget _buildBody(BuildContext context) {
    final rating = store.getProductRating(product.id);
    if (rating == null) {
      return GlowBackground(
        glow: Alignment.center,
        child: _buildEmpty(context),
      );
    }
    final reviews = store.listReviews(product.id);
    return GlowBackground(
      glow: const Alignment(0, -0.6),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.l),
        child: ListView(
          children: [
            RatingSummary(rating: rating, reviews: reviews),
            const SizedBox(height: AppSpacing.m),
            for (final review in reviews) ReviewPlate(review: review),
          ],
        ),
      ),
    );
  }

  Widget _buildEmpty(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.l),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: AppSpacing.s,
          children: [
            const AppIllustration(
              name: 'glass_star',
              fallbackIcon: Icons.star_outline,
            ),
            Text(
              'Отзывов пока нет',
              style: text.headlineSmall,
              textAlign: TextAlign.center,
            ),
            Text('Станьте первым после заказа', style: text.bodySmall),
          ],
        ),
      ),
    );
  }

  Widget? _buildBottomBar(BuildContext context) {
    if (store.hasOwnReview(product.id)) {
      return null;
    }
    const margin = EdgeInsets.fromLTRB(
      AppSpacing.l,
      0,
      AppSpacing.l,
      AppSpacing.s,
    );
    if (store.canAddReview(product.id)) {
      return SafeArea(
        minimum: margin,
        child: FilledButton(
          key: const Key('add_review'),
          onPressed: () => _openForm(context),
          child: const Text('Оставить отзыв'),
        ),
      );
    }
    return SafeArea(
      minimum: margin,
      child: GlassPanel(
        child: Row(
          spacing: AppSpacing.m,
          children: [
            const Icon(Icons.lock_outline),
            Expanded(
              child: Text(
                'Отзыв можно оставить после получения заказа с этим товаром',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
