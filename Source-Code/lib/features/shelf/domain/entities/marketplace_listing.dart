enum ListingCategory { uniform, textbook, supplies }

enum ListingOffer { exchange, free }

class MarketplaceListing {
  const MarketplaceListing({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.condition,
    required this.offer,
    required this.city,
    required this.seller,
    required this.coverColorValue,
    required this.isFeatured,
    this.schoolClass,
    this.uniformSize,
  });

  final String id;
  final String title;
  final String description;
  final ListingCategory category;
  final String condition;
  final ListingOffer offer;
  final String city;
  final String seller;
  final int coverColorValue;
  final bool isFeatured;
  final String? schoolClass;
  final String? uniformSize;
}
