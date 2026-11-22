import 'dart:async';

import 'package:korochka/data/bake_schedule.dart';
import 'package:korochka/data/bakery_store.dart';
import 'package:korochka/format/datetime.dart';
import 'package:korochka/models/product.dart';
import 'package:korochka/theme.dart';
import 'package:korochka/widgets/glass_panel.dart';
import 'package:korochka/widgets/product_image.dart';
import 'package:material_ui/material_ui.dart';

class OvenCard extends StatefulWidget {
  const OvenCard({super.key, required this.store, required this.onOpen});

  final BakeryStore store;
  final ValueChanged<Product> onOpen;

  @override
  State<OvenCard> createState() => _OvenCardState();
}

class _OvenCardState extends State<OvenCard> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {});
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final now = widget.store.now;
    final bake = findNextBake(widget.store.listProducts(null), now);
    if (bake == null) {
      return const SizedBox.shrink();
    }
    return GlassPanel(
      key: const Key('oven_card'),
      child: Row(
        spacing: AppSpacing.m,
        children: [
          Expanded(flex: 3, child: _buildDetails(bake, now)),
          Expanded(
            flex: 2,
            child: AspectRatio(
              aspectRatio: 1,
              child: ProductImage(product: bake.product, size: 120),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetails(NextBake bake, DateTime now) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Из печи через',
          style: theme.textTheme.bodyLarge?.copyWith(color: muted),
        ),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            formatCountdown(bake.time.difference(now)),
            style: theme.textTheme.displaySmall,
          ),
        ),
        Text(
          bake.product.name,
          style: theme.textTheme.titleMedium,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: AppSpacing.s),
        FilledButton(
          key: const Key('oven_open'),
          style: FilledButton.styleFrom(
            minimumSize: const Size(0, 44),
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.l),
          ),
          onPressed: () => widget.onOpen(bake.product),
          child: const Text('Взять тёплым'),
        ),
      ],
    );
  }
}
