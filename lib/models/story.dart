const int storySeconds = 5;
const Duration storyDuration = Duration(seconds: storySeconds);

class Story {
  const Story({
    required this.productId,
    required this.authorName,
    required this.image,
    required this.caption,
  });

  final int productId;
  final String authorName;
  final String image;
  final String caption;
}
