class Review {
  Review({
    required this.productId,
    required this.authorName,
    required this.authorPhone,
    required this.rating,
    required this.text,
    required this.createdAt,
  });

  final int productId;
  final String authorName;
  final String authorPhone;
  final int rating;
  final String text;
  final DateTime createdAt;
}
