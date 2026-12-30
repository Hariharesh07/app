import 'package:material_ui/material_ui.dart';

import '../../domain/entities/marketplace_listing.dart';
import '../../domain/usecases/get_marketplace_listings.dart';
import 'listing_detail_page.dart';
import 'marketplace_navigation_pages.dart';
import '../widgets/marketplace_listing_card.dart';

class ShelfPage extends StatefulWidget {
  const ShelfPage({required this.getMarketplaceListings, super.key});

  final GetMarketplaceListings getMarketplaceListings;

  @override
  State<ShelfPage> createState() => _ShelfPageState();
}

class _ShelfPageState extends State<ShelfPage> {
  static const _destinations = [
    _Destination('Home', Icons.home_outlined),
    _Destination('Explore', Icons.explore_outlined),
    _Destination('Add Item', Icons.add_circle_outline_rounded),
    _Destination('My Requests', Icons.swap_horiz_rounded),
    _Destination('Profile', Icons.person_outline_rounded),
  ];

  static const _categories = [
    _CategoryFilter('All', null, Icons.grid_view_rounded),
    _CategoryFilter(
      'Uniforms',
      ListingCategory.uniform,
      Icons.checkroom_rounded,
    ),
    _CategoryFilter(
      'Textbooks',
      ListingCategory.textbook,
      Icons.menu_book_rounded,
    ),
    _CategoryFilter(
      'School supplies',
      ListingCategory.supplies,
      Icons.backpack_rounded,
    ),
    _CategoryFilter('Free finds', null, Icons.volunteer_activism_rounded),
  ];

  late final Future<List<MarketplaceListing>> _listingsFuture = widget
      .getMarketplaceListings();
  final Set<String> _savedIds = {};
  final List<MarketplaceListing> _userListings = [];
  final List<MarketplaceListing> _requests = [];
  final TextEditingController _searchController = TextEditingController();
  int _selectedDestination = 0;
  String _selectedCategory = 'All';
  String _searchQuery = '';

  bool _showSaved = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 900;
        final isExtended = constraints.maxWidth >= 1200;

        return Scaffold(
          body: SafeArea(
            child: Row(
              children: [
                if (isWide) _buildRail(context, extended: isExtended),
                Expanded(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1320),
                      child: switch (_selectedDestination) {
                        0 || 1 => _buildDashboard(context, isWide: isWide),
                        2 => AddListingPage(onPublish: _publishListing),
                        3 => MyRequestsPage(
                          requests: _requests,
                          onExplore: () => _selectDestination(1),
                        ),
                        _ => ProfilePage(
                          savedCount: _savedIds.length,
                          listingCount: _userListings.length,
                          requestCount: _requests.length,
                        ),
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
          bottomNavigationBar: isWide
              ? null
              : NavigationBar(
                  selectedIndex: _selectedDestination,
                  onDestinationSelected: _selectDestination,
                  destinations: [
                    for (final destination in _destinations)
                      NavigationDestination(
                        icon: Icon(destination.icon),
                        label: destination.label == 'My Requests'
                            ? 'My reqs'
                            : destination.label,
                      ),
                  ],
                ),
        );
      },
    );
  }

  Widget _buildRail(BuildContext context, {required bool extended}) {
    return NavigationRail(
      selectedIndex: _selectedDestination,
      onDestinationSelected: _selectDestination,
      extended: extended,
      labelType: extended ? null : NavigationRailLabelType.all,
      leading: Padding(
        padding: const EdgeInsets.symmetric(vertical: 24),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.auto_stories_rounded,
              color: Theme.of(context).colorScheme.primary,
            ),
            if (extended) ...[
              const SizedBox(width: 10),
              Text(
                'ShelfLoop',
                style: Theme.of(context).textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
            ],
          ],
        ),
      ),
      destinations: [
        for (final destination in _destinations)
          NavigationRailDestination(
            icon: Icon(destination.icon),
            label: Text(destination.label),
          ),
      ],
    );
  }

  Widget _buildDashboard(BuildContext context, {required bool isWide}) {
    final theme = Theme.of(context);
    final padding = isWide ? 36.0 : 20.0;
    final isHome = _selectedDestination == 0 && !_showSaved;

    return FutureBuilder<List<MarketplaceListing>>(
      future: _listingsFuture,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.cloud_off_rounded, size: 40),
                  const SizedBox(height: 12),
                  Text(
                    'We couldn’t load listings just now. Please try again.',
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          );
        }

        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final listings = [..._userListings, ...snapshot.data!];
        final visibleListings = listings.where(_matchesFilters).toList();
        final featured = visibleListings
            .where((listing) => listing.isFeatured)
            .toList();
        final latest = visibleListings
            .where((listing) => !listing.isFeatured)
            .toList();

        return SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(padding, 22, padding, 36),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildTopBar(context, isWide: isWide),
              const SizedBox(height: 24),
              if (isHome) _buildWelcomeBanner(context, isWide: isWide),
              if (isHome) const SizedBox(height: 28),
              Text(
                _showSaved
                    ? 'Your saved finds'
                    : isHome
                    ? 'Find your next good thing'
                    : 'Explore community listings',
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 7),
              Text(
                _showSaved
                    ? 'All the listings you’ve saved, together.'
                    : isHome
                    ? 'Search nearby uniforms, textbooks, and school essentials.'
                    : 'Browse uniforms, textbooks, and school essentials nearby.',
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 18),
              _buildSearch(context, isWide: isWide, listings: listings),
              const SizedBox(height: 16),
              _buildCategoryFilters(context),
              if (isHome && featured.isNotEmpty) ...[
                const SizedBox(height: 28),
                _buildSectionTitle(
                  context,
                  title: 'Featured for you',
                  trailing: 'Handpicked nearby',
                ),
                const SizedBox(height: 14),
                _buildFeaturedListings(featured),
              ],
              const SizedBox(height: 28),
              _buildSectionTitle(
                context,
                title: _showSaved
                    ? 'Saved listings'
                    : isHome
                    ? 'Latest listings'
                    : 'All listings',
                trailing: '${visibleListings.length} finds',
              ),
              const SizedBox(height: 14),
              if (visibleListings.isEmpty)
                _buildEmptyState(context)
              else if (_showSaved || !isHome)
                _buildListingGrid(
                  visibleListings,
                  isWide: isWide,
                  columns: isWide ? 3 : 2,
                )
              else if (latest.isEmpty)
                _buildEmptyState(context)
              else
                _buildListingGrid(
                  latest,
                  isWide: isWide,
                  columns: isWide ? 3 : 2,
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTopBar(BuildContext context, {required bool isWide}) {
    final theme = Theme.of(context);

    return Row(
      children: [
        if (!isWide) ...[
          Icon(Icons.auto_stories_rounded, color: theme.colorScheme.primary),
          const SizedBox(width: 8),
          Text(
            'ShelfLoop',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
        ] else
          const Spacer(),
        const Spacer(),
        IconButton(
          tooltip: 'Saved listings',
          onPressed: _openSaved,
          icon: const Icon(Icons.favorite_border_rounded),
        ),
        const SizedBox(width: 8),
        CircleAvatar(
          radius: 21,
          backgroundColor: theme.colorScheme.secondaryContainer,
          child: Text(
            'S',
            style: TextStyle(
              color: theme.colorScheme.onSecondaryContainer,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildWelcomeBanner(BuildContext context, {required bool isWide}) {
    final theme = Theme.of(context);

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(isWide ? 28 : 22),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [theme.colorScheme.secondary, theme.colorScheme.primary],
        ),
        borderRadius: BorderRadius.circular(26),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final compact = constraints.maxWidth < 500;
          final message = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'WELCOME TO YOUR COMMUNITY',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: Colors.white.withValues(alpha: 0.8),
                  letterSpacing: 1.15,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Good things find their next home.',
                style: theme.textTheme.headlineSmall?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  height: 1.12,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Swap a textbook, pass on a uniform, or give something away.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: Colors.white.withValues(alpha: 0.88),
                  height: 1.4,
                ),
              ),
            ],
          );
          final art = Container(
            width: 96,
            height: 96,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(26),
            ),
            child: const Icon(
              Icons.volunteer_activism_rounded,
              color: Colors.white,
              size: 52,
            ),
          );

          if (compact) {
            return Row(
              children: [
                Expanded(child: message),
                const SizedBox(width: 12),
                art,
              ],
            );
          }
          return Row(
            children: [
              Expanded(child: message),
              const SizedBox(width: 24),
              art,
            ],
          );
        },
      ),
    );
  }

  Widget _buildSearch(
    BuildContext context, {
    required bool isWide,
    required List<MarketplaceListing> listings,
  }) {
    final theme = Theme.of(context);
    final suggestions = _searchSuggestions(listings);

    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: isWide ? 620 : double.infinity),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            key: const ValueKey('listing-search'),
            controller: _searchController,
            textInputAction: TextInputAction.search,
            onChanged: (value) => setState(() => _searchQuery = value),
            decoration: InputDecoration(
              hintText: 'Search uniforms, textbooks, supplies...',
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: _searchQuery.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Clear search',
                      onPressed: () {
                        _searchController.clear();
                        setState(() => _searchQuery = '');
                      },
                      icon: const Icon(Icons.close_rounded),
                    ),
            ),
          ),
          if (suggestions.isNotEmpty)
            Card(
              margin: const EdgeInsets.only(top: 8),
              elevation: 1,
              clipBehavior: Clip.antiAlias,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final suggestion in suggestions)
                    ListTile(
                      key: ValueKey(
                        'search-suggestion-${_suggestionKey(suggestion)}',
                      ),
                      dense: true,
                      leading: Icon(
                        suggestion == 'Uniforms' || suggestion == 'Textbooks'
                            ? Icons.category_outlined
                            : Icons.search_rounded,
                        color: theme.colorScheme.primary,
                      ),
                      title: Text(suggestion),
                      onTap: () => _selectSearchSuggestion(suggestion),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  List<String> _searchSuggestions(List<MarketplaceListing> listings) {
    final query = _searchQuery.trim().toLowerCase();
    if (query.isEmpty) return const [];

    final candidates = <String>[
      'Uniforms',
      'Textbooks',
      for (final listing in listings) listing.title,
    ];
    return candidates
        .where(
          (candidate) =>
              candidate.toLowerCase() != query &&
              candidate.toLowerCase().contains(query),
        )
        .toSet()
        .take(5)
        .toList();
  }

  String _suggestionKey(String suggestion) =>
      suggestion.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '-');

  void _selectSearchSuggestion(String suggestion) {
    _searchController.value = TextEditingValue(
      text: suggestion,
      selection: TextSelection.collapsed(offset: suggestion.length),
    );
    FocusScope.of(context).unfocus();
    setState(() => _searchQuery = suggestion);
  }

  Widget _buildCategoryFilters(BuildContext context) {
    final theme = Theme.of(context);

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final category in _categories) ...[
            Padding(
              padding: const EdgeInsets.only(right: 9),
              child: ChoiceChip(
                avatar: Icon(
                  category.icon,
                  size: 17,
                  color: _selectedCategory == category.label
                      ? theme.colorScheme.onSecondaryContainer
                      : theme.colorScheme.onSurfaceVariant,
                ),
                label: Text(category.label),
                selected: _selectedCategory == category.label,
                onSelected: (_) =>
                    setState(() => _selectedCategory = category.label),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSectionTitle(
    BuildContext context, {
    required String title,
    required String trailing,
  }) {
    final theme = Theme.of(context);

    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        Text(
          trailing,
          style: theme.textTheme.labelMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  Widget _buildFeaturedListings(List<MarketplaceListing> listings) {
    return SizedBox(
      height: 286,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: listings.length,
        separatorBuilder: (context, index) => const SizedBox(width: 14),
        itemBuilder: (context, index) =>
            SizedBox(width: 258, child: _buildCard(listings[index])),
      ),
    );
  }

  Widget _buildListingGrid(
    List<MarketplaceListing> listings, {
    required bool isWide,
    required int columns,
  }) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final count = constraints.maxWidth < 410 ? 1 : columns;
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: listings.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: count,
            crossAxisSpacing: 14,
            mainAxisSpacing: 14,
            childAspectRatio: count == 1
                ? (constraints.maxWidth < 340 ? 0.92 : 1.02)
                : isWide
                ? 0.78
                : 0.72,
          ),
          itemBuilder: (context, index) => _buildCard(listings[index]),
        );
      },
    );
  }

  Widget _buildCard(MarketplaceListing listing) {
    return MarketplaceListingCard(
      listing: listing,
      isSaved: _savedIds.contains(listing.id),
      onTap: () => _openListingDetails(listing),
      onToggleSaved: () => _toggleSaved(listing),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 36),
      child: Center(
        child: Column(
          children: [
            Icon(
              _showSaved
                  ? Icons.favorite_border_rounded
                  : Icons.search_off_rounded,
              size: 40,
              color: theme.colorScheme.secondary,
            ),
            const SizedBox(height: 12),
            Text(
              _showSaved
                  ? 'Save a listing to find it here.'
                  : 'No listings match that search yet.',
              style: theme.textTheme.bodyLarge,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  bool _matchesFilters(MarketplaceListing listing) {
    if (_showSaved && !_savedIds.contains(listing.id)) return false;

    final category = _categories.firstWhere(
      (filter) => filter.label == _selectedCategory,
    );
    if (category.category != null && listing.category != category.category) {
      return false;
    }
    if (_selectedCategory == 'Free finds' &&
        listing.offer != ListingOffer.free) {
      return false;
    }

    final query = _searchQuery.trim().toLowerCase();
    final categoryName = switch (listing.category) {
      ListingCategory.uniform => 'uniforms',
      ListingCategory.textbook => 'textbooks',
      ListingCategory.supplies => 'school supplies',
    };
    return query.isEmpty ||
        listing.title.toLowerCase().contains(query) ||
        listing.description.toLowerCase().contains(query) ||
        listing.city.toLowerCase().contains(query) ||
        listing.seller.toLowerCase().contains(query) ||
        categoryName.contains(query);
  }

  void _toggleSaved(MarketplaceListing listing) {
    setState(() {
      if (!_savedIds.add(listing.id)) _savedIds.remove(listing.id);
    });
  }

  void _openListingDetails(MarketplaceListing listing) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ListingDetailPage(
          listing: listing,
          isSaved: _savedIds.contains(listing.id),
          onToggleSaved: () => _toggleSaved(listing),
          onRequest: () {
            Navigator.of(context).pop();
            _addRequest(listing);
          },
        ),
      ),
    );
  }

  void _selectDestination(int index) {
    setState(() {
      _selectedDestination = index;
      _showSaved = false;
    });
  }

  void _openSaved() {
    setState(() {
      _selectedDestination = 1;
      _showSaved = true;
    });
  }

  void _publishListing(MarketplaceListing listing) {
    setState(() {
      _userListings.insert(0, listing);
      _selectedDestination = 0;
      _selectedCategory = 'All';
      _searchQuery = '';
      _searchController.clear();
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Listing added for this session.')),
    );
  }

  void _addRequest(MarketplaceListing listing) {
    setState(() {
      if (!_requests.any((request) => request.id == listing.id)) {
        _requests.insert(0, listing);
      }
      _selectedDestination = 3;
      _showSaved = false;
    });
  }
}

class _Destination {
  const _Destination(this.label, this.icon);

  final String label;
  final IconData icon;
}

class _CategoryFilter {
  const _CategoryFilter(this.label, this.category, this.icon);

  final String label;
  final ListingCategory? category;
  final IconData icon;
}
