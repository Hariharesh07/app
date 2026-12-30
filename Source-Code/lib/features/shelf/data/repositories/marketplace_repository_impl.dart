import '../../domain/entities/marketplace_listing.dart';
import '../../domain/repositories/marketplace_repository.dart';
import '../datasources/sample_marketplace_data_source.dart';

class MarketplaceRepositoryImpl implements MarketplaceRepository {
  const MarketplaceRepositoryImpl(this._dataSource);

  final SampleMarketplaceDataSource _dataSource;

  @override
  Future<List<MarketplaceListing>> getListings() => _dataSource.fetchListings();
}
