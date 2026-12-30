import '../entities/marketplace_listing.dart';
import '../repositories/marketplace_repository.dart';

class GetMarketplaceListings {
  const GetMarketplaceListings(this._repository);

  final MarketplaceRepository _repository;

  Future<List<MarketplaceListing>> call() => _repository.getListings();
}
