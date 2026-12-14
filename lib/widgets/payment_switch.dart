import 'package:korochka/models/order.dart';
import 'package:material_ui/material_ui.dart';

class PaymentSwitch extends StatelessWidget {
  const PaymentSwitch({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  final PaymentMethod selected;
  final ValueChanged<PaymentMethod> onChanged;

  @override
  Widget build(BuildContext context) {
    return SegmentedButton(
      showSelectedIcon: false,
      segments: [
        for (final method in PaymentMethod.values)
          ButtonSegment(value: method, label: Text(method.shortTitle)),
      ],
      selected: {selected},
      onSelectionChanged: (selection) => onChanged(selection.first),
    );
  }
}
