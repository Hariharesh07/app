import 'package:flutter/widgets.dart';

import 'app/shelfloop_app.dart';
import 'features/shelf/data/datasources/sample_marketplace_data_source.dart';
import 'features/shelf/data/repositories/marketplace_repository_impl.dart';
import 'features/shelf/domain/usecases/get_marketplace_listings.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  final getMarketplaceListings = GetMarketplaceListings(
    MarketplaceRepositoryImpl(SampleMarketplaceDataSource()),
  );

  runApp(ShelfLoopApp(getMarketplaceListings: getMarketplaceListings));
}
