import 'package:material_ui/material_ui.dart';

import '../../domain/entities/marketplace_listing.dart';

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
  final PageController _galleryController = PageController();
  late bool _isSaved = widget.isSaved;
  int _selectedImage = 0;

  @override
  void dispose() {
    _galleryController.dispose();
    super.dispose();
  }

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
                  _buildGallery(context, accent),
                  const SizedBox(height: 12),
                  Center(
                    child: Text(
                      'Illustration ${_selectedImage + 1} of 3',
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

  Widget _buildGallery(BuildContext context, Color accent) {
    final theme = Theme.of(context);

    return Column(
      children: [
        SizedBox(
          height: 290,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: PageView.builder(
              controller: _galleryController,
              key: const ValueKey('listing-image-gallery'),
              itemCount: 3,
              onPageChanged: (index) => setState(() => _selectedImage = index),
              itemBuilder: (context, index) {
                final background = Color.lerp(
                  accent,
                  theme.colorScheme.tertiary,
                  index * 0.18,
                )!;
                return _IllustratedListingImage(
                  listing: widget.listing,
                  background: background,
                  imageIndex: index,
                );
              },
            ),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var index = 0; index < 3; index++)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 5),
                child: InkWell(
                  key: ValueKey('gallery-thumbnail-$index'),
                  onTap: () => _galleryController.animateToPage(
                    index,
                    duration: const Duration(milliseconds: 260),
                    curve: Curves.easeInOut,
                  ),
                  borderRadius: BorderRadius.circular(10),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    width: index == _selectedImage ? 48 : 40,
                    height: 42,
                    decoration: BoxDecoration(
                      color: Color.lerp(
                        accent,
                        theme.colorScheme.tertiary,
                        index * 0.18,
                      )!.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: index == _selectedImage
                            ? theme.colorScheme.primary
                            : theme.colorScheme.outlineVariant,
                        width: index == _selectedImage ? 2 : 1,
                      ),
                    ),
                    child: Icon(
                      _galleryIcon(widget.listing.category, index),
                      size: 21,
                      color: accent,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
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

  IconData _galleryIcon(ListingCategory category, int index) {
    return switch (category) {
      ListingCategory.uniform => [
        Icons.checkroom_rounded,
        Icons.dry_cleaning_rounded,
        Icons.local_laundry_service_rounded,
      ][index],
      ListingCategory.textbook => [
        Icons.menu_book_rounded,
        Icons.bookmark_added_rounded,
        Icons.auto_stories_rounded,
      ][index],
      ListingCategory.supplies => [
        Icons.backpack_rounded,
        Icons.edit_note_rounded,
        Icons.school_rounded,
      ][index],
    };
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

class _IllustratedListingImage extends StatelessWidget {
  const _IllustratedListingImage({
    required this.listing,
    required this.background,
    required this.imageIndex,
  });

  final MarketplaceListing listing;
  final Color background;
  final int imageIndex;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final icon = switch (listing.category) {
      ListingCategory.uniform => [
        Icons.checkroom_rounded,
        Icons.dry_cleaning_rounded,
        Icons.local_laundry_service_rounded,
      ][imageIndex],
      ListingCategory.textbook => [
        Icons.menu_book_rounded,
        Icons.bookmark_added_rounded,
        Icons.auto_stories_rounded,
      ][imageIndex],
      ListingCategory.supplies => [
        Icons.backpack_rounded,
        Icons.edit_note_rounded,
        Icons.school_rounded,
      ][imageIndex],
    };

    return Semantics(
      label: 'Illustration ${imageIndex + 1} of ${listing.title}',
      child: Stack(
        fit: StackFit.expand,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  background.withValues(alpha: 0.18),
                  background.withValues(alpha: 0.48),
                ],
              ),
            ),
          ),
          Positioned(
            left: -38,
            bottom: -96,
            child: Container(
              width: 220,
              height: 220,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.16),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Positioned(
            right: -24,
            top: -56,
            child: Container(
              width: 180,
              height: 180,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.13),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Center(
            child: Container(
              width: 158,
              height: 158,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.72),
                borderRadius: BorderRadius.circular(38),
                boxShadow: [
                  BoxShadow(
                    color: theme.colorScheme.primary.withValues(alpha: 0.12),
                    blurRadius: 28,
                    offset: const Offset(0, 12),
                  ),
                ],
              ),
              child: Icon(icon, size: 84, color: background),
            ),
          ),
          Positioned(
            left: 16,
            bottom: 14,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.84),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                'Item illustration',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurface,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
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
