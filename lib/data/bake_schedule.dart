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

class NextBake {
  const NextBake({required this.product, required this.time});

  final Product product;
  final DateTime time;
}

NextBake? findNextBake(List<Product> products, DateTime now) {
  NextBake? nearest;
  for (final category in [ProductCategory.pastry, ProductCategory.bread]) {
    final time = findNextBakeTime(category, now);
    final product = _findAvailableProduct(products, category);
    if (time == null || product == null) {
      continue;
    }
    if (nearest == null || time.isBefore(nearest.time)) {
      nearest = NextBake(product: product, time: time);
    }
  }
  return nearest;
}

Product? _findAvailableProduct(
  List<Product> products,
  ProductCategory category,
) {
  for (final product in products) {
    if (product.category == category && product.isAvailable) {
      return product;
    }
  }
  return null;
}
