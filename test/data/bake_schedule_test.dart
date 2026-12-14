import 'package:flutter_test/flutter_test.dart';
import 'package:korochka/data/bake_schedule.dart';
import 'package:korochka/data/bakery_store.dart';
import 'package:korochka/data/seed_products.dart';
import 'package:korochka/models/cart_item.dart';
import 'package:korochka/models/product.dart';

void main() {
  late BakeryStore store;

  setUp(() {
    store = BakeryStore(now: DateTime(2026, 11, 16, 10, 0));
  });

  test('listBakeHours', () {
    expect(listBakeHours(ProductCategory.bread), [8, 12, 16]);
    expect(listBakeHours(ProductCategory.pastry), [8, 11, 14, 17]);
    expect(listBakeHours(ProductCategory.cakes), isEmpty);
    expect(listBakeHours(ProductCategory.drinks), isEmpty);
  });

  test('findNextBakeTime: strictly later than now', () {
    expect(
      findNextBakeTime(ProductCategory.bread, DateTime(2026, 11, 16, 10, 0)),
      DateTime(2026, 11, 16, 12, 0),
    );
    expect(
      findNextBakeTime(ProductCategory.pastry, DateTime(2026, 11, 16, 10, 0)),
      DateTime(2026, 11, 16, 11, 0),
    );
    expect(
      findNextBakeTime(ProductCategory.bread, DateTime(2026, 11, 16, 12, 0)),
      DateTime(2026, 11, 16, 16, 0),
    );
  });

  test('findNextBakeTime: category without a schedule', () {
    expect(
      findNextBakeTime(ProductCategory.drinks, DateTime(2026, 11, 16, 10, 0)),
      isNull,
    );
  });

  test('findNextBakeTime: in the evening the next batch is tomorrow', () {
    expect(
      findNextBakeTime(ProductCategory.bread, DateTime(2026, 11, 16, 16, 0)),
      DateTime(2026, 11, 17, 8, 0),
    );
    expect(
      findNextBakeTime(ProductCategory.bread, DateTime(2026, 11, 30, 18, 0)),
      DateTime(2026, 12, 1, 8, 0),
    );
  });

  test('isWarmSlot: warm for 30 minutes after baking', () {
    final cart = [CartItem(product: store.findProduct(5)!)];
    expect(isWarmSlot(DateTime(2026, 11, 16, 10, 30), cart), isFalse);
    expect(isWarmSlot(DateTime(2026, 11, 16, 11, 0), cart), isTrue);
    expect(isWarmSlot(DateTime(2026, 11, 16, 11, 30), cart), isTrue);
    expect(isWarmSlot(DateTime(2026, 11, 16, 12, 0), cart), isFalse);
  });

  test('isWarmSlot: drinks, cakes and an empty cart are never warm', () {
    final cart = [
      CartItem(product: store.findProduct(12)!),
      CartItem(product: store.findProduct(10)!),
    ];
    expect(isWarmSlot(DateTime(2026, 11, 16, 8, 0), cart), isFalse);
    expect(isWarmSlot(DateTime(2026, 11, 16, 8, 0), []), isFalse);
  });

  test('isWarmSlot: one warm product in the cart is enough', () {
    final cart = [
      CartItem(product: store.findProduct(12)!),
      CartItem(product: store.findProduct(1)!),
    ];
    expect(isWarmSlot(DateTime(2026, 11, 16, 12, 0), cart), isTrue);
    expect(isWarmSlot(DateTime(2026, 11, 16, 11, 0), cart), isFalse);
  });

  test('findNextBake: pastry is nearest', () {
    final bake = findNextBake(seedProducts(), DateTime(2026, 11, 16, 10, 0))!;
    expect(bake.product.id, 5);
    expect(bake.time, DateTime(2026, 11, 16, 11, 0));
  });

  test('findNextBake: bread is nearest', () {
    final bake = findNextBake(seedProducts(), DateTime(2026, 11, 16, 11, 30))!;
    expect(bake.product.id, 1);
    expect(bake.time, DateTime(2026, 11, 16, 12, 0));
  });

  test('findNextBake: pastry wins a tie', () {
    final bake = findNextBake(seedProducts(), DateTime(2026, 11, 16, 7, 0))!;
    expect(bake.product.id, 5);
    expect(bake.time, DateTime(2026, 11, 16, 8, 0));
  });

  test('findNextBake: tomorrow after the last batch', () {
    final bake = findNextBake(seedProducts(), DateTime(2026, 11, 16, 17, 30))!;
    expect(bake.product.id, 5);
    expect(bake.time, DateTime(2026, 11, 17, 8, 0));
  });

  test('findNextBake: other category when nothing is available', () {
    final products = [
      for (final product in seedProducts())
        if (product.category == ProductCategory.pastry)
          product.copyWith(isAvailable: false)
        else
          product,
    ];
    final bake = findNextBake(products, DateTime(2026, 11, 16, 10, 0))!;
    expect(bake.product.id, 1);
    expect(bake.time, DateTime(2026, 11, 16, 12, 0));
  });

  test('findNextBake: null when nothing is available', () {
    final products = [
      for (final product in seedProducts())
        if (product.category == ProductCategory.pastry ||
            product.category == ProductCategory.bread)
          product.copyWith(isAvailable: false)
        else
          product,
    ];
    expect(findNextBake(products, DateTime(2026, 11, 16, 10, 0)), isNull);
  });
}
