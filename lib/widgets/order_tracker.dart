import 'package:korochka/models/order.dart';
import 'package:korochka/theme.dart';
import 'package:material_ui/material_ui.dart';

const List<OrderStatus> trackerSteps = [
  OrderStatus.created,
  OrderStatus.inProgress,
  OrderStatus.ready,
  OrderStatus.completed,
];

class OrderTracker extends StatelessWidget {
  const OrderTracker({super.key, required this.status, this.showLabels = true});

  final OrderStatus status;
  final bool showLabels;

  @override
  Widget build(BuildContext context) {
    final doneCount = trackerSteps.indexOf(status) + 1;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var index = 0; index < trackerSteps.length; index++)
          Expanded(child: _buildStep(context, index, doneCount)),
      ],
    );
  }

  Widget _buildStep(BuildContext context, int index, int doneCount) {
    final theme = Theme.of(context);
    final isDone = index < doneCount;
    final isLast = index == trackerSteps.length - 1;
    final color = _findColor(theme, isDone);
    var labelColor = theme.colorScheme.onSurfaceVariant;
    if (isDone) {
      labelColor = color;
    }
    return Column(
      spacing: AppSpacing.xs,
      children: [
        Row(
          children: [
            _buildLine(index == 0 ? null : color),
            _buildDot(index, isDone, color),
            _buildLine(
              isLast ? null : _findColor(theme, index + 1 < doneCount),
            ),
          ],
        ),
        if (showLabels)
          Text(
            trackerSteps[index].title,
            style: theme.textTheme.labelMedium?.copyWith(color: labelColor),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
      ],
    );
  }

  Color _findColor(ThemeData theme, bool isDone) {
    if (isDone) {
      return theme.colorScheme.tertiary;
    }
    return theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.4);
  }

  Widget _buildLine(Color? color) {
    return Expanded(child: Container(height: 2, color: color));
  }

  Widget _buildDot(int index, bool isDone, Color color) {
    return Container(
      key: Key(isDone ? 'step_done_$index' : 'step_todo_$index'),
      width: 14,
      height: 14,
      decoration: BoxDecoration(
        color: isDone ? color : null,
        border: Border.all(color: color, width: 2),
        shape: BoxShape.circle,
      ),
    );
  }
}
