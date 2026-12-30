enum ListingCategory { uniform, textbook, supplies }

enum ListingOffer { exchange, free }

enum ListingModerationStatus { pending, approved, rejected }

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
    this.moderationStatus = ListingModerationStatus.pending,
    this.isAvailable = true,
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
  final ListingModerationStatus moderationStatus;
  final bool isAvailable;

  MarketplaceListing copyWith({
    String? title,
    String? description,
    String? condition,
    String? city,
    ListingModerationStatus? moderationStatus,
    bool? isAvailable,
  }) {
    return MarketplaceListing(
      id: id,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category,
      condition: condition ?? this.condition,
      offer: offer,
      city: city ?? this.city,
      seller: seller,
      coverColorValue: coverColorValue,
      isFeatured: isFeatured,
      schoolClass: schoolClass,
      uniformSize: uniformSize,
      moderationStatus: moderationStatus ?? this.moderationStatus,
      isAvailable: isAvailable ?? this.isAvailable,
    );
  }
}
