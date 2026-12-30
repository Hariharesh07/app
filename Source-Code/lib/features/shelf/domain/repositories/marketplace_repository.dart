import '../entities/marketplace_listing.dart';

abstract interface class MarketplaceRepository {
  Future<List<MarketplaceListing>> getListings();
}
