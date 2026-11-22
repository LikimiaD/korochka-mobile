import 'package:korochka/models/cart_item.dart';
import 'package:korochka/models/product.dart';

const int warmMinutes = 30;

List<int> listBakeHours(ProductCategory category) {
  switch (category) {
    case ProductCategory.bread:
      return [8, 12, 16];
    case ProductCategory.pastry:
      return [8, 11, 14, 17];
    case ProductCategory.cakes:
    case ProductCategory.drinks:
      return [];
  }
}

DateTime? findNextBakeTime(ProductCategory category, DateTime now) {
  final hours = listBakeHours(category);
  if (hours.isEmpty) {
    return null;
  }
  for (final hour in hours) {
    final bakeTime = DateTime(now.year, now.month, now.day, hour);
    if (bakeTime.isAfter(now)) {
      return bakeTime;
    }
  }
  return DateTime(now.year, now.month, now.day + 1, hours.first);
}

bool isWarmSlot(DateTime slot, List<CartItem> cart) {
  for (final item in cart) {
    for (final hour in listBakeHours(item.product.category)) {
      final bakeTime = DateTime(slot.year, slot.month, slot.day, hour);
      final warmUntil = bakeTime.add(const Duration(minutes: warmMinutes));
      if (!slot.isBefore(bakeTime) && !slot.isAfter(warmUntil)) {
        return true;
      }
    }
  }
  return false;
}
