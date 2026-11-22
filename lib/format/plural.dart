String pluralizeOrders(int count) {
  final lastTwoDigits = count % 100;
  final lastDigit = count % 10;
  if (lastTwoDigits >= 11 && lastTwoDigits <= 14) {
    return 'заказов';
  }
  if (lastDigit == 1) {
    return 'заказ';
  }
  if (lastDigit >= 2 && lastDigit <= 4) {
    return 'заказа';
  }
  return 'заказов';
}
