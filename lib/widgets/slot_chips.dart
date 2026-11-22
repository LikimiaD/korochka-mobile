import 'package:korochka/data/bake_schedule.dart';
import 'package:korochka/format/datetime.dart';
import 'package:korochka/models/cart_item.dart';
import 'package:korochka/theme.dart';
import 'package:material_ui/material_ui.dart';

class SlotChips extends StatelessWidget {
  const SlotChips({
    super.key,
    required this.slots,
    required this.selected,
    required this.cart,
    required this.onSelected,
  });

  final List<DateTime> slots;
  final DateTime selected;
  final List<CartItem> cart;
  final ValueChanged<DateTime> onSelected;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.l,
        0,
        AppSpacing.l,
        AppSpacing.s,
      ),
      child: Row(
        spacing: AppSpacing.s,
        children: [for (final slot in slots) _buildChip(context, slot)],
      ),
    );
  }

  Widget _buildChip(BuildContext context, DateTime slot) {
    final theme = Theme.of(context);
    final time = formatTime(slot);
    final isWarm = isWarmSlot(slot, cart);
    final noteSize = theme.textTheme.labelSmall?.fontSize;
    return ChoiceChip(
      key: Key('slot_${time.replaceAll(':', '')}'),
      selected: slot == selected,
      avatar: isWarm
          ? Icon(Icons.local_fire_department, color: theme.colorScheme.tertiary)
          : null,
      label: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(time),
          if (isWarm)
            Text('тёплым из печи', style: TextStyle(fontSize: noteSize)),
        ],
      ),
      onSelected: (value) => onSelected(slot),
    );
  }
}
