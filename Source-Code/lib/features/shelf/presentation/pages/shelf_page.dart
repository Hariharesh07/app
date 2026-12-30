import 'package:material_ui/material_ui.dart';

import '../../domain/entities/marketplace_listing.dart';
import '../../domain/entities/marketplace_request.dart';
import '../../domain/entities/shelf_notification.dart';
import '../../domain/usecases/get_marketplace_listings.dart';
import 'listing_detail_page.dart';
import 'marketplace_navigation_pages.dart';
import 'notification_center_page.dart';
import 'request_pages.dart';
import '../widgets/marketplace_listing_card.dart';

enum _ListingSort { recommended, title, city, condition }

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
  final List<MarketplaceRequest> _requests = [];
  final List<ShelfNotification> _notifications = [
    const ShelfNotification(
      id: 'sample-request',
      type: ShelfNotificationType.request,
      title: 'A new exchange request arrived',
      message: 'A community member is interested in an item you shared.',
      receivedLabel: '5 min ago',
      isRead: false,
      isSample: true,
    ),
    const ShelfNotification(
      id: 'sample-approval',
      type: ShelfNotificationType.approval,
      title: 'Your listing has been approved',
      message: 'Your textbook listing is ready to find a new home.',
      receivedLabel: 'Today',
      isRead: false,
      isSample: true,
    ),
    const ShelfNotification(
      id: 'sample-rejection',
      type: ShelfNotificationType.rejection,
      title: 'A listing needs an update',
      message:
          'Review the listing details and make changes before resubmitting.',
      receivedLabel: 'Yesterday',
      isRead: true,
      isSample: true,
    ),
    const ShelfNotification(
      id: 'sample-message',
      type: ShelfNotificationType.message,
      title: 'You have a new message',
      message: 'A member sent you a note about arranging an exchange.',
      receivedLabel: 'Yesterday',
      isRead: false,
      isSample: true,
    ),
  ];
  final TextEditingController _searchController = TextEditingController();
  int _selectedDestination = 0;
  String _selectedCategory = 'All';
  String _searchQuery = '';
  bool _showMyProducts = false;
  bool _returnToProductsAfterPublish = false;
  MarketplaceListing? _editingListing;
  String? _selectedSchoolClass;
  String? _selectedUniformSize;
  String? _selectedCondition;
  String? _selectedCity;
  ListingOffer? _selectedOffer;
  _ListingSort _selectedSort = _ListingSort.recommended;

  bool _showSaved = false;
  bool _showNotifications = false;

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
                        2 => AddListingPage(
                          onPublish: _publishListing,
                          initialListing: _editingListing,
                          onCancel: _cancelEditingListing,
                        ),
                        3 => MyRequestsPage(
                          requests: _requests,
                          onExplore: () => _selectDestination(1),
                        ),
                        _ =>
                          _showMyProducts
                              ? MyProductsPage(
                                  products: _userListings,
                                  onBack: () =>
                                      setState(() => _showMyProducts = false),
                                  onAddProduct: _startAddListing,
                                  onEdit: _editListing,
                                  onDelete: _deleteListing,
                                  onAvailabilityChanged:
                                      _setListingAvailability,
                                )
                              : ProfilePage(
                                  savedCount: _savedIds.length,
                                  listingCount: _userListings.length,
                                  requestCount: _requests.length,
                                  onManageProducts: () =>
                                      setState(() => _showMyProducts = true),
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

    if (_showNotifications) {
      return NotificationCenterPage(
        notifications: _notifications,
        onBack: () => setState(() => _showNotifications = false),
        onMarkRead: _markNotificationRead,
        onMarkAllRead: _markAllNotificationsRead,
      );
    }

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
        _sortListings(visibleListings);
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
              _buildCategoryFilters(context, listings: listings),
              if (isHome &&
                  featured.isNotEmpty &&
                  _selectedSort == _ListingSort.recommended) ...[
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
                    ? _selectedSort == _ListingSort.recommended
                          ? 'Latest listings'
                          : 'Sorted results'
                    : 'All listings',
                trailing: '${visibleListings.length} finds',
              ),
              const SizedBox(height: 14),
              if (visibleListings.isEmpty)
                _buildEmptyState(context)
              else if (_showSaved ||
                  !isHome ||
                  _selectedSort != _ListingSort.recommended)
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
        const SizedBox(width: 4),
        IconButton(
          key: const ValueKey('open-notification-center'),
          tooltip: 'Notifications ($_unreadNotificationCount unread)',
          onPressed: () => setState(() => _showNotifications = true),
          icon: Stack(
            clipBehavior: Clip.none,
            children: [
              const Icon(Icons.notifications_none_rounded),
              if (_unreadNotificationCount > 0)
                Positioned(
                  top: -7,
                  right: -8,
                  child: Container(
                    key: const ValueKey('notification-unread-badge'),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 5,
                      vertical: 2,
                    ),
                    constraints: const BoxConstraints(minWidth: 17),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.error,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '$_unreadNotificationCount',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.onError,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
            ],
          ),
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

  Widget _buildCategoryFilters(
    BuildContext context, {
    required List<MarketplaceListing> listings,
  }) {
    final theme = Theme.of(context);
    final activeFilterCount =
        (_selectedCategory == 'All' ? 0 : 1) +
        (_selectedSchoolClass == null ? 0 : 1) +
        (_selectedUniformSize == null ? 0 : 1) +
        (_selectedCondition == null ? 0 : 1) +
        (_selectedCity == null || _selectedCity!.isEmpty ? 0 : 1) +
        (_selectedOffer == null ? 0 : 1) +
        (_selectedSort == _ListingSort.recommended ? 0 : 1);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SingleChildScrollView(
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
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          key: const ValueKey('marketplace-filters'),
          onPressed: () => _openFilters(listings),
          icon: const Icon(Icons.tune_rounded),
          label: Text(
            activeFilterCount == 0
                ? 'Filters & sort'
                : 'Filters & sort ($activeFilterCount)',
          ),
        ),
      ],
    );
  }

  List<String> _filterOptions(Iterable<String?> values) {
    final options =
        values
            .whereType<String>()
            .map((value) => value.trim())
            .where((value) => value.isNotEmpty)
            .toSet()
            .toList()
          ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
    return options;
  }

  Future<void> _openFilters(List<MarketplaceListing> listings) async {
    final selection = await showModalBottomSheet<_MarketplaceFilterSelection>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => _MarketplaceFilterSheet(
        initial: _MarketplaceFilterSelection(
          category: _selectedCategory,
          schoolClass: _selectedSchoolClass,
          uniformSize: _selectedUniformSize,
          condition: _selectedCondition,
          city: _selectedCity,
          offer: _selectedOffer,
          sort: _selectedSort,
        ),
        schoolClasses: _filterOptions(
          listings.map((listing) => listing.schoolClass),
        ),
        uniformSizes: _filterOptions(
          listings.map((listing) => listing.uniformSize),
        ),
        conditions: _filterOptions(
          listings.map((listing) => listing.condition),
        ),
      ),
    );
    if (!mounted || selection == null) return;

    setState(() {
      _selectedCategory = selection.category;
      _selectedSchoolClass = selection.schoolClass;
      _selectedUniformSize = selection.uniformSize;
      _selectedCondition = selection.condition;
      _selectedCity = selection.city;
      _selectedOffer = selection.offer;
      _selectedSort = selection.sort;
    });
  }

  void _sortListings(List<MarketplaceListing> listings) {
    switch (_selectedSort) {
      case _ListingSort.recommended:
        return;
      case _ListingSort.title:
        listings.sort(
          (a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()),
        );
        return;
      case _ListingSort.city:
        listings.sort(
          (a, b) => a.city.toLowerCase().compareTo(b.city.toLowerCase()),
        );
        return;
      case _ListingSort.condition:
        listings.sort(
          (a, b) =>
              a.condition.toLowerCase().compareTo(b.condition.toLowerCase()),
        );
        return;
    }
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

    if (_selectedSchoolClass != null &&
        listing.schoolClass?.toLowerCase() !=
            _selectedSchoolClass!.toLowerCase()) {
      return false;
    }
    if (_selectedUniformSize != null &&
        listing.uniformSize?.toLowerCase() !=
            _selectedUniformSize!.toLowerCase()) {
      return false;
    }
    if (_selectedCondition != null &&
        listing.condition.toLowerCase() != _selectedCondition!.toLowerCase()) {
      return false;
    }
    if (_selectedCity != null &&
        !listing.city.toLowerCase().contains(_selectedCity!.toLowerCase())) {
      return false;
    }
    if (_selectedOffer != null && listing.offer != _selectedOffer) {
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
        listing.schoolClass?.toLowerCase().contains(query) == true ||
        listing.uniformSize?.toLowerCase().contains(query) == true ||
        categoryName.contains(query);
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
          onRequest: () => _startRequest(listing),
        ),
      ),
    );
  }

  void _startRequest(MarketplaceListing listing) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => RequestFormPage(
          listing: listing,
          onSubmit: _addRequest,
          onViewRequests: _showRequests,
          onContinueBrowsing: _showHome,
        ),
      ),
    );
  }

  void _selectDestination(int index) {
    setState(() {
      _selectedDestination = index;
      _showSaved = false;
      _showMyProducts = false;
      _showNotifications = false;
      _editingListing = null;
      _returnToProductsAfterPublish = false;
    });
  }

  void _openSaved() {
    setState(() {
      _selectedDestination = 1;
      _showSaved = true;
      _showMyProducts = false;
      _showNotifications = false;
    });
  }

  void _publishListing(MarketplaceListing listing) {
    final existingIndex = _userListings.indexWhere(
      (item) => item.id == listing.id,
    );
    final wasEditing = existingIndex >= 0;
    setState(() {
      if (existingIndex >= 0) {
        _userListings[existingIndex] = listing;
      } else {
        _userListings.insert(0, listing);
      }

      final returnToProducts =
          existingIndex >= 0 || _returnToProductsAfterPublish;
      _selectedDestination = returnToProducts ? 4 : 0;
      _showMyProducts = returnToProducts;
      _editingListing = null;
      _returnToProductsAfterPublish = false;
      if (!returnToProducts) {
        _selectedCategory = 'All';
        _searchQuery = '';
        _searchController.clear();
        _selectedSchoolClass = null;
        _selectedUniformSize = null;
        _selectedCondition = null;
        _selectedCity = null;
        _selectedOffer = null;
        _selectedSort = _ListingSort.recommended;
      }
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          wasEditing
              ? 'Product updated for this session.'
              : 'Listing saved for this session.',
        ),
      ),
    );
  }

  void _startAddListing() {
    setState(() {
      _editingListing = null;
      _returnToProductsAfterPublish = true;
      _selectedDestination = 2;
    });
  }

  void _editListing(MarketplaceListing listing) {
    setState(() {
      _editingListing = listing;
      _returnToProductsAfterPublish = true;
      _selectedDestination = 2;
    });
  }

  void _cancelEditingListing() {
    setState(() {
      _editingListing = null;
      _returnToProductsAfterPublish = false;
      _showMyProducts = true;
      _selectedDestination = 4;
    });
  }

  void _deleteListing(MarketplaceListing listing) {
    setState(() {
      _userListings.removeWhere((item) => item.id == listing.id);
    });
  }

  void _setListingAvailability(MarketplaceListing listing, bool available) {
    setState(() {
      final index = _userListings.indexWhere((item) => item.id == listing.id);
      if (index >= 0) {
        _userListings[index] = listing.copyWith(isAvailable: available);
      }
    });
  }

  void _addRequest(MarketplaceRequest request) {
    setState(() {
      _requests.insert(0, request);
    });
  }

  void _showRequests() {
    setState(() {
      _selectedDestination = 3;
      _showSaved = false;
      _showMyProducts = false;
    });
  }

  void _showHome() {
    setState(() {
      _selectedDestination = 0;
      _showSaved = false;
      _showMyProducts = false;
      _showNotifications = false;
    });
  }

  int get _unreadNotificationCount =>
      _notifications.where((notification) => !notification.isRead).length;

  void _markNotificationRead(String id) {
    final index = _notifications.indexWhere(
      (notification) => notification.id == id,
    );
    if (index < 0 || _notifications[index].isRead) return;
    setState(() {
      _notifications[index] = _notifications[index].copyWith(isRead: true);
    });
  }

  void _markAllNotificationsRead() {
    setState(() {
      for (var index = 0; index < _notifications.length; index++) {
        _notifications[index] = _notifications[index].copyWith(isRead: true);
      }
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

class _MarketplaceFilterSelection {
  const _MarketplaceFilterSelection({
    required this.category,
    required this.schoolClass,
    required this.uniformSize,
    required this.condition,
    required this.city,
    required this.offer,
    required this.sort,
  });

  final String category;
  final String? schoolClass;
  final String? uniformSize;
  final String? condition;
  final String? city;
  final ListingOffer? offer;
  final _ListingSort sort;
}

class _MarketplaceFilterSheet extends StatefulWidget {
  const _MarketplaceFilterSheet({
    required this.initial,
    required this.schoolClasses,
    required this.uniformSizes,
    required this.conditions,
  });

  final _MarketplaceFilterSelection initial;
  final List<String> schoolClasses;
  final List<String> uniformSizes;
  final List<String> conditions;

  @override
  State<_MarketplaceFilterSheet> createState() =>
      _MarketplaceFilterSheetState();
}

class _MarketplaceFilterSheetState extends State<_MarketplaceFilterSheet> {
  static const _any = 'Any';

  late String _category = widget.initial.category;
  late String? _schoolClass = widget.initial.schoolClass;
  late String? _uniformSize = widget.initial.uniformSize;
  late String? _condition = widget.initial.condition;
  late ListingOffer? _offer = widget.initial.offer;
  late _ListingSort _sort = widget.initial.sort;
  late final TextEditingController _cityController = TextEditingController(
    text: widget.initial.city ?? '',
  );

  @override
  void dispose() {
    _cityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final height = MediaQuery.sizeOf(context).height;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: height * 0.85),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Filters & sort',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Close filters',
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      _dropdown(
                        keyName: 'filter-category',
                        label: 'Category',
                        value: _category,
                        options: const [
                          'All',
                          'Uniforms',
                          'Textbooks',
                          'School supplies',
                          'Free finds',
                        ],
                        onChanged: (value) =>
                            setState(() => _category = value ?? 'All'),
                      ),
                      _dropdown(
                        keyName: 'filter-school-class',
                        label: 'School class',
                        value: _schoolClass,
                        options: widget.schoolClasses,
                        onChanged: (value) =>
                            setState(() => _schoolClass = _optional(value)),
                      ),
                      _dropdown(
                        keyName: 'filter-uniform-size',
                        label: 'Uniform size',
                        value: _uniformSize,
                        options: widget.uniformSizes,
                        onChanged: (value) =>
                            setState(() => _uniformSize = _optional(value)),
                      ),
                      _dropdown(
                        keyName: 'filter-condition',
                        label: 'Condition',
                        value: _condition,
                        options: widget.conditions,
                        onChanged: (value) =>
                            setState(() => _condition = _optional(value)),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: TextField(
                          key: const ValueKey('filter-city'),
                          controller: _cityController,
                          textCapitalization: TextCapitalization.words,
                          decoration: const InputDecoration(
                            labelText: 'City',
                            hintText: 'Any city',
                            prefixIcon: Icon(Icons.location_on_outlined),
                          ),
                        ),
                      ),
                      _dropdown(
                        keyName: 'filter-offer',
                        label: 'Offer type',
                        value: switch (_offer) {
                          ListingOffer.free => 'Free',
                          ListingOffer.exchange => 'Exchange',
                          null => null,
                        },
                        options: const ['Free', 'Exchange'],
                        onChanged: (value) => setState(
                          () => _offer = switch (value) {
                            'Free' => ListingOffer.free,
                            'Exchange' => ListingOffer.exchange,
                            _ => null,
                          },
                        ),
                      ),
                      DropdownButtonFormField<_ListingSort>(
                        key: const ValueKey('filter-sort'),
                        initialValue: _sort,
                        isExpanded: true,
                        decoration: const InputDecoration(labelText: 'Sort by'),
                        items: const [
                          DropdownMenuItem(
                            value: _ListingSort.recommended,
                            child: Text('Recommended'),
                          ),
                          DropdownMenuItem(
                            value: _ListingSort.title,
                            child: Text('Title A–Z'),
                          ),
                          DropdownMenuItem(
                            value: _ListingSort.city,
                            child: Text('City A–Z'),
                          ),
                          DropdownMenuItem(
                            value: _ListingSort.condition,
                            child: Text('Condition A–Z'),
                          ),
                        ],
                        onChanged: (value) {
                          if (value != null) setState(() => _sort = value);
                        },
                      ),
                      const SizedBox(height: 8),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  TextButton(
                    key: const ValueKey('clear-marketplace-filters'),
                    onPressed: _clearFilters,
                    child: const Text('Clear all'),
                  ),
                  const Spacer(),
                  FilledButton(
                    key: const ValueKey('apply-marketplace-filters'),
                    onPressed: () => Navigator.of(context).pop(_selection()),
                    child: const Text('Show results'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _dropdown({
    required String keyName,
    required String label,
    required String? value,
    required List<String> options,
    required ValueChanged<String?> onChanged,
  }) {
    final items = <String>[_any, ...options.where((option) => option != _any)];
    final selectedValue = value != null && items.contains(value) ? value : _any;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: DropdownButtonFormField<String>(
        key: ValueKey(keyName),
        initialValue: selectedValue,
        isExpanded: true,
        decoration: InputDecoration(labelText: label),
        items: [
          for (final item in items)
            DropdownMenuItem(value: item, child: Text(item)),
        ],
        onChanged: (value) => onChanged(value == _any ? null : value),
      ),
    );
  }

  String? _optional(String? value) =>
      value == null || value == _any ? null : value;

  _MarketplaceFilterSelection _selection() {
    final city = _cityController.text.trim();
    return _MarketplaceFilterSelection(
      category: _category,
      schoolClass: _schoolClass,
      uniformSize: _uniformSize,
      condition: _condition,
      city: city.isEmpty ? null : city,
      offer: _offer,
      sort: _sort,
    );
  }

  void _clearFilters() {
    setState(() {
      _category = 'All';
      _schoolClass = null;
      _uniformSize = null;
      _condition = null;
      _cityController.clear();
      _offer = null;
      _sort = _ListingSort.recommended;
    });
  }
}
