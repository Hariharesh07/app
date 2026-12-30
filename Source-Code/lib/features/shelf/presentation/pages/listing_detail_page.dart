import 'package:material_ui/material_ui.dart';

import '../../domain/entities/marketplace_listing.dart';
import '../widgets/listing_image.dart';

class ListingDetailPage extends StatefulWidget {
  const ListingDetailPage({
    required this.listing,
    required this.isSaved,
    required this.onToggleSaved,
    required this.onRequest,
    super.key,
  });

  final MarketplaceListing listing;
  final bool isSaved;
  final VoidCallback onToggleSaved;
  final VoidCallback onRequest;

  @override
  State<ListingDetailPage> createState() => _ListingDetailPageState();
}

class _ListingDetailPageState extends State<ListingDetailPage> {
  late bool _isSaved = widget.isSaved;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final listing = widget.listing;
    final accent = Color(listing.coverColorValue);
    final category = _categoryName(listing.category);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Listing details'),
        actions: [
          IconButton(
            tooltip: _isSaved ? 'Remove saved item' : 'Save item',
            onPressed: _toggleSaved,
            icon: Icon(
              _isSaved ? Icons.favorite_rounded : Icons.favorite_border_rounded,
              color: _isSaved ? Colors.redAccent : null,
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1020),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildGallery(),
                  const SizedBox(height: 12),
                  Center(
                    child: Text(
                      'Representative item photo',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  const SizedBox(height: 22),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _DetailTag(label: category, color: accent),
                      _DetailTag(
                        label: listing.condition,
                        color: theme.colorScheme.secondary,
                      ),
                      _DetailTag(
                        label: listing.offer == ListingOffer.free
                            ? 'Free donation'
                            : 'Exchange',
                        color: theme.colorScheme.tertiary,
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text(
                    listing.title,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      height: 1.15,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 12,
                    runSpacing: 8,
                    children: [
                      _buildListingMetadata(
                        context,
                        Icons.location_on_outlined,
                        listing.city,
                      ),
                      _buildListingMetadata(
                        context,
                        Icons.verified_outlined,
                        'Community listing',
                        color: theme.colorScheme.tertiary,
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  _sectionLabel(context, 'About this item'),
                  const SizedBox(height: 8),
                  Text(
                    listing.description,
                    style: theme.textTheme.bodyLarge?.copyWith(height: 1.55),
                  ),
                  const SizedBox(height: 24),
                  _sectionLabel(context, 'Offered by'),
                  const SizedBox(height: 10),
                  _buildOwnerCard(context),
                  const SizedBox(height: 20),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.secondaryContainer,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.shield_outlined,
                          color: theme.colorScheme.onSecondaryContainer,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Arrange exchanges and hand-offs thoughtfully. '
                            'ShelfLoop never asks you to share private details here.',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSecondaryContainer,
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(20, 10, 20, 14),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1020),
            child: SizedBox(
              width: double.infinity,
              height: 54,
              child: FilledButton.icon(
                key: const ValueKey('listing-request-action'),
                onPressed: widget.onRequest,
                icon: Icon(
                  listing.offer == ListingOffer.free
                      ? Icons.volunteer_activism_rounded
                      : Icons.swap_horiz_rounded,
                ),
                label: Text(
                  listing.offer == ListingOffer.free
                      ? 'Request this donation'
                      : 'Request an exchange',
                ),
                style: FilledButton.styleFrom(
                  backgroundColor: theme.colorScheme.primary,
                  foregroundColor: theme.colorScheme.onPrimary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildGallery() {
    return SizedBox(
      height: 290,
      width: double.infinity,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: ListingImage(
          key: const ValueKey('listing-image-gallery'),
          listing: widget.listing,
        ),
      ),
    );
  }

  Widget _buildOwnerCard(BuildContext context) {
    final theme = Theme.of(context);
    final ownerInitial = widget.listing.seller.isEmpty
        ? '?'
        : widget.listing.seller[0].toUpperCase();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 25,
            backgroundColor: theme.colorScheme.secondaryContainer,
            child: Text(
              ownerInitial,
              style: theme.textTheme.titleMedium?.copyWith(
                color: theme.colorScheme.onSecondaryContainer,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.listing.seller,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  'ShelfLoop community member · ${widget.listing.city}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          Icon(
            Icons.verified_rounded,
            color: theme.colorScheme.tertiary,
            size: 21,
          ),
        ],
      ),
    );
  }

  Widget _sectionLabel(BuildContext context, String label) {
    return Text(
      label,
      style: Theme.of(context).textTheme.titleMedium
          ?.copyWith(fontWeight: FontWeight.w800),
    );
  }

  Widget _buildListingMetadata(
    BuildContext context,
    IconData icon,
    String label, {
    Color? color,
  }) {
    final theme = Theme.of(context);
    final foreground = color ?? theme.colorScheme.onSurfaceVariant;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 19, color: foreground),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodyMedium?.copyWith(color: foreground),
          ),
        ),
      ],
    );
  }

  String _categoryName(ListingCategory category) {
    return switch (category) {
      ListingCategory.uniform => 'Uniform',
      ListingCategory.textbook => 'Textbook',
      ListingCategory.supplies => 'School supplies',
    };
  }

  void _toggleSaved() {
    setState(() => _isSaved = !_isSaved);
    widget.onToggleSaved();
  }
}

class _DetailTag extends StatelessWidget {
  const _DetailTag({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelMedium
            ?.copyWith(color: color, fontWeight: FontWeight.w700),
      ),
    );
  }
}
