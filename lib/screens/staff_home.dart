import 'package:korochka/data/bakery_store.dart';
import 'package:korochka/screens/auth_screen.dart';
import 'package:korochka/screens/report_screen.dart';
import 'package:korochka/screens/staff_orders_screen.dart';
import 'package:korochka/screens/stock_screen.dart';
import 'package:korochka/theme.dart';
import 'package:korochka/widgets/glass_panel.dart';
import 'package:korochka/widgets/glow_background.dart';
import 'package:material_ui/material_ui.dart';

enum StaffTab {
  orders('Очередь заказов'),
  stock('Товары в наличии'),
  report('Отчёт за сегодня');

  const StaffTab(this.title);

  final String title;
}

class StaffHome extends StatefulWidget {
  const StaffHome({super.key, required this.store});

  final BakeryStore store;

  @override
  State<StaffHome> createState() => _StaffHomeState();
}

class _StaffHomeState extends State<StaffHome> {
  StaffTab _tab = StaffTab.orders;

  void _logout() {
    widget.store.logoutAccount();
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute<void>(
        builder: (context) => AuthScreen(store: widget.store),
      ),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: FittedBox(fit: BoxFit.scaleDown, child: Text(_tab.title)),
        titleTextStyle: Theme.of(context).textTheme.headlineMedium,
        actions: [
          IconButton(
            onPressed: _logout,
            tooltip: 'Выйти',
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: GlowBackground(
        glow: const Alignment(0, -0.7),
        child: SafeArea(child: _buildBody()),
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(
          AppSpacing.l,
          0,
          AppSpacing.l,
          AppSpacing.s,
        ),
        child: GlassPanel(
          padding: EdgeInsets.zero,
          radius: AppRadius.bar,
          child: _buildNavigationBar(),
        ),
      ),
    );
  }

  Widget _buildBody() {
    return switch (_tab) {
      StaffTab.orders => StaffOrdersScreen(store: widget.store),
      StaffTab.stock => StockScreen(store: widget.store),
      StaffTab.report => ReportScreen(store: widget.store),
    };
  }

  Widget _buildNavigationBar() {
    return NavigationBar(
      selectedIndex: _tab.index,
      onDestinationSelected: (index) {
        setState(() {
          _tab = StaffTab.values[index];
        });
      },
      destinations: const [
        NavigationDestination(
          icon: Icon(Icons.receipt_long_outlined),
          label: 'Заказы',
        ),
        NavigationDestination(
          icon: Icon(Icons.inventory_2_outlined),
          label: 'Товары',
        ),
        NavigationDestination(icon: Icon(Icons.bar_chart), label: 'Отчёт'),
      ],
    );
  }
}
