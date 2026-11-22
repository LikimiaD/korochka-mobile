String pluralizeOrders(int count) {
  return _pluralizeWord(count, one: 'заказ', few: 'заказа', many: 'заказов');
}

String pluralizeReviews(int count) {
  return _pluralizeWord(count, one: 'отзыв', few: 'отзыва', many: 'отзывов');
}

String _pluralizeWord(
  int count, {
  required String one,
  required String few,
  required String many,
}) {
  final lastTwoDigits = count % 100;
  final lastDigit = count % 10;
  if (lastTwoDigits >= 11 && lastTwoDigits <= 14) {
    return many;
  }
  if (lastDigit == 1) {
    return one;
  }
  if (lastDigit >= 2 && lastDigit <= 4) {
    return few;
  }
  return many;
}
