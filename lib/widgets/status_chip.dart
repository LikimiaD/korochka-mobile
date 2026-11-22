import 'package:korochka/models/order.dart';
import 'package:korochka/theme.dart';
import 'package:korochka/theme_colors.dart';
import 'package:material_ui/material_ui.dart';

class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.status});

  final OrderStatus status;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = _findStatusColor();
    final tint = color.withValues(alpha: 0.12);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s,
        vertical: AppSpacing.xs,
      ),
      decoration: ShapeDecoration(
        color: Color.alphaBlend(tint, theme.colorScheme.surfaceBright),
        shape: const StadiumBorder(),
      ),
      child: Text(
        status.title,
        style: theme.textTheme.labelMedium?.copyWith(color: color),
      ),
    );
  }

  Color _findStatusColor() {
    switch (status) {
      case OrderStatus.created:
        return AppColors.statusCreated;
      case OrderStatus.inProgress:
        return AppColors.statusInProgress;
      case OrderStatus.ready:
        return AppColors.statusReady;
      case OrderStatus.completed:
        return AppColors.statusCompleted;
      case OrderStatus.cancelled:
        return AppColors.statusCancelled;
    }
  }
}
