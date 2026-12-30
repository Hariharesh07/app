class Book {
  const Book({
    required this.id,
    required this.title,
    required this.author,
    required this.category,
    required this.coverColorValue,
    this.progress,
  });

  final String id;
  final String title;
  final String author;
  final String category;
  final int coverColorValue;
  final double? progress;
}
