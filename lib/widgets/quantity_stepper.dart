import 'package:material_ui/material_ui.dart';

class QuantityStepper extends StatelessWidget {
  const QuantityStepper({
    super.key,
    required this.quantity,
    required this.onMinus,
    required this.onPlus,
    this.minusKey,
    this.plusKey,
  });

  final int quantity;
  final VoidCallback onMinus;
  final VoidCallback onPlus;
  final Key? minusKey;
  final Key? plusKey;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: theme.colorScheme.surface,
        shape: const StadiumBorder(),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            key: minusKey,
            onPressed: onMinus,
            icon: const Icon(Icons.remove),
          ),
          Text('$quantity', style: theme.textTheme.titleMedium),
          IconButton(
            key: plusKey,
            onPressed: onPlus,
            icon: const Icon(Icons.add),
          ),
        ],
      ),
    );
  }
}
