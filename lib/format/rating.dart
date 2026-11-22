String formatRating(double rating) {
  return rating.toStringAsFixed(1).replaceAll('.', ',');
}
