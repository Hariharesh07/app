import 'package:material_ui/material_ui.dart';

import '../core/theme/app_theme.dart';
import '../features/shelf/domain/usecases/get_marketplace_listings.dart';
import '../features/shelf/presentation/pages/splash_page.dart';

class ShelfLoopApp extends StatelessWidget {
  const ShelfLoopApp({required this.getMarketplaceListings, super.key});

  final GetMarketplaceListings getMarketplaceListings;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ShelfLoop',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: ShelfLoopSplash(getMarketplaceListings: getMarketplaceListings),
    );
  }
}
