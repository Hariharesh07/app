import 'marketplace_listing.dart';

class MarketplaceRequest {
  const MarketplaceRequest({
    required this.id,
    required this.listing,
    required this.requesterName,
    required this.requesterEmail,
    required this.requesterPhone,
    required this.requesterCity,
    required this.message,
    required this.createdAt,
    this.offeredItemTitle,
    this.offeredItemDetails,
  });

  final String id;
  final MarketplaceListing listing;
  final String requesterName;
  final String requesterEmail;
  final String requesterPhone;
  final String requesterCity;
  final String message;
  final DateTime createdAt;
  final String? offeredItemTitle;
  final String? offeredItemDetails;
}
