import 'package:flutter_test/flutter_test.dart';
import 'package:korochka/format/plural.dart';

void main() {
  test('pluralizeOrders', () {
    expect(pluralizeOrders(1), 'заказ');
    expect(pluralizeOrders(2), 'заказа');
    expect(pluralizeOrders(4), 'заказа');
    expect(pluralizeOrders(5), 'заказов');
    expect(pluralizeOrders(11), 'заказов');
    expect(pluralizeOrders(21), 'заказ');
  });
}
