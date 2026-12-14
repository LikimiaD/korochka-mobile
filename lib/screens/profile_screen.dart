import 'package:korochka/data/bakery_store.dart';
import 'package:korochka/data/loyalty.dart';
import 'package:korochka/format/theme_mode.dart';
import 'package:korochka/models/order.dart';
import 'package:korochka/models/product.dart';
import 'package:korochka/screens/auth_screen.dart';
import 'package:korochka/screens/avatar_sheet.dart';
import 'package:korochka/screens/my_orders_screen.dart';
import 'package:korochka/screens/order_details_screen.dart';
import 'package:korochka/screens/product_screen.dart';
import 'package:korochka/screens/security_screen.dart';
import 'package:korochka/screens/theme_sheet.dart';
import 'package:korochka/theme.dart';
import 'package:korochka/widgets/app_illustration.dart';
import 'package:korochka/widgets/glow_background.dart';
import 'package:korochka/widgets/loyalty_card_view.dart';
import 'package:korochka/widgets/news_card.dart';
import 'package:korochka/widgets/order_tile.dart';
import 'package:korochka/widgets/profile_header.dart';
import 'package:korochka/widgets/profile_menu.dart';
import 'package:material_ui/material_ui.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key, required this.store});

  final BakeryStore store;

  void _openScreen(BuildContext context, Widget screen) {
    Navigator.push(
      context,
      MaterialPageRoute<void>(builder: (context) => screen),
    );
  }

  void _openAvatarSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (context) => AvatarSheet(store: store),
    );
  }

  void _openThemeSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (context) => ThemeSheet(store: store),
    );
  }

  void _logout(BuildContext context) {
    store.logoutAccount();
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute<void>(builder: (context) => AuthScreen(store: store)),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return GlowBackground(
      glow: const Alignment(0, -0.6),
      child: SafeArea(
        bottom: false,
        child: ListenableBuilder(
          listenable: store,
          builder: (context, child) => _buildPage(context),
        ),
      ),
    );
  }

  Widget _buildPage(BuildContext context) {
    final account = store.currentAccount;
    if (account == null) {
      return const SizedBox.shrink();
    }
    final text = Theme.of(context).textTheme;
    final orders = store.myOrders;
    final barHeight = MediaQuery.paddingOf(context).bottom;
    return ListView(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.l,
        AppSpacing.l,
        AppSpacing.l,
        barHeight + AppSpacing.l,
      ),
      children: [
        ProfileHeader(
          account: account,
          onEditAvatar: () => _openAvatarSheet(context),
        ),
        const SizedBox(height: AppSpacing.l),
        LoyaltyCardView(card: buildLoyaltyCard(orders)),
        const SizedBox(height: AppSpacing.s),
        Row(
          children: [
            Expanded(child: Text('Мои заказы', style: text.titleLarge)),
            TextButton(
              key: const Key('all_orders'),
              onPressed: () =>
                  _openScreen(context, MyOrdersScreen(store: store)),
              child: const Text('Все'),
            ),
          ],
        ),
        if (orders.isEmpty) _buildNoOrders(context),
        if (orders.isNotEmpty) _buildNewestOrder(context, orders.first),
        const SizedBox(height: AppSpacing.m),
        Text('Новости', style: text.titleLarge),
        const SizedBox(height: AppSpacing.s),
        _buildNews(context),
        const SizedBox(height: AppSpacing.l),
        ProfileMenu(
          themeTitle: formatThemeMode(store.themeMode),
          onTheme: () => _openThemeSheet(context),
          onSecurity: () => _openScreen(context, SecurityScreen(store: store)),
          onLogout: () => _logout(context),
        ),
      ],
    );
  }

  Widget _buildNoOrders(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.l),
        child: Row(
          spacing: AppSpacing.m,
          children: [
            const AppIllustration(
              name: 'glass_receipt',
              fallbackIcon: Icons.receipt_long_outlined,
              size: 56,
            ),
            Expanded(
              child: Text(
                'У вас пока нет заказов',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNewestOrder(BuildContext context, Order order) {
    return OrderTile(
      order: order,
      now: store.now,
      showCustomer: false,
      showTracker: true,
      onTap: () => _openScreen(
        context,
        OrderDetailsScreen(
          store: store,
          orderNumber: order.number,
          byStaff: false,
        ),
      ),
    );
  }

  Widget _buildNews(BuildContext context) {
    final cards = <Widget>[];
    for (final news in store.news) {
      final Product? product = store.findProduct(news.productId);
      if (product == null) {
        continue;
      }
      cards.add(
        Expanded(
          child: NewsCard(
            news: news,
            product: product,
            onTap: () => _openScreen(
              context,
              ProductScreen(store: store, product: product),
            ),
          ),
        ),
      );
    }
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.m,
        children: cards,
      ),
    );
  }
}
