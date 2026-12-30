import 'package:material_ui/material_ui.dart';

import '../../domain/entities/marketplace_listing.dart';

class ListingImage extends StatelessWidget {
  const ListingImage({
    required this.listing,
    this.fit = BoxFit.cover,
    super.key,
  });

  final MarketplaceListing listing;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    final color = Color(listing.coverColorValue);
    final icon = switch (listing.category) {
      ListingCategory.uniform => Icons.checkroom_rounded,
      ListingCategory.textbook => Icons.menu_book_rounded,
      ListingCategory.supplies => Icons.backpack_rounded,
    };

    return Image.asset(
      listing.displayImageAsset,
      fit: fit,
      semanticLabel: listing.title,
      errorBuilder: (context, error, stackTrace) => ColoredBox(
        color: color.withValues(alpha: 0.14),
        child: Center(child: Icon(icon, size: 42, color: color)),
      ),
    );
  }
}
