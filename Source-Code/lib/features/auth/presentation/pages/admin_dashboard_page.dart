import 'package:material_ui/material_ui.dart';

import '../../../shelf/domain/entities/marketplace_listing.dart';
import '../../../shelf/domain/usecases/get_marketplace_listings.dart';

class AdminDashboardPage extends StatefulWidget {
  const AdminDashboardPage({required this.getMarketplaceListings, super.key});

  final GetMarketplaceListings getMarketplaceListings;

  @override
  State<AdminDashboardPage> createState() => _AdminDashboardPageState();
}

class _AdminDashboardPageState extends State<AdminDashboardPage> {
  static const _reviewFilters = ['All', 'Pending', 'Approved', 'Rejected'];

  late final Future<List<MarketplaceListing>> _listingsFuture = widget
      .getMarketplaceListings();
  final Map<String, ListingModerationStatus> _listingStatuses = {
    'school-uniform-set': ListingModerationStatus.pending,
    'science-textbook': ListingModerationStatus.pending,
    'school-backpack': ListingModerationStatus.pending,
    'english-reader': ListingModerationStatus.approved,
    'uniform-sweater': ListingModerationStatus.rejected,
    'geometry-kit': ListingModerationStatus.approved,
    'maths-textbook': ListingModerationStatus.pending,
  };
  final Map<String, _ExchangeRequestStatus> _requestStatuses = {
    'exchange-request-1': _ExchangeRequestStatus.pending,
    'exchange-request-2': _ExchangeRequestStatus.pending,
  };
  final List<_AdminActivity> _activities = [
    _AdminActivity(
      id: 'activity-request-1',
      title: 'New exchange request',
      message: 'Meera Shah requested the Science textbook · Grade 8.',
      age: '5 min ago',
    ),
    _AdminActivity(
      id: 'activity-listing-1',
      title: 'Listing submitted for review',
      message: 'A new school uniform set is waiting for approval.',
      age: '18 min ago',
    ),
    _AdminActivity(
      id: 'activity-message-1',
      title: 'New community message',
      message: 'A member sent a message about arranging a hand-off.',
      age: '1 hr ago',
      isRead: true,
    ),
  ];
  String _selectedReviewFilter = 'Pending';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      appBar: AppBar(
        titleSpacing: 20,
        title: Row(
          children: [
            Icon(
              Icons.admin_panel_settings_rounded,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(width: 10),
            const Flexible(
              child: Text('ShelfLoop Admin', overflow: TextOverflow.ellipsis),
            ),
          ],
        ),
        actions: [
          TextButton.icon(
            key: const ValueKey('admin-exit'),
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(Icons.logout_rounded),
            label: const Text('Exit'),
          ),
          const SizedBox(width: 12),
        ],
      ),
      body: SafeArea(
        top: false,
        child: FutureBuilder<List<MarketplaceListing>>(
          future: _listingsFuture,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    'Could not load the admin dashboard data. Please try again.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyLarge,
                  ),
                ),
              );
            }
            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }

            final listings = snapshot.data!;
            return _buildDashboard(context, listings);
          },
        ),
      ),
    );
  }

  Widget _buildDashboard(
    BuildContext context,
    List<MarketplaceListing> listings,
  ) {
    final members = listings.map((listing) => listing.seller).toSet().length;
    final pendingReviews = listings
        .where(
          (listing) => _statusFor(listing) == ListingModerationStatus.pending,
        )
        .length;
    final pendingExchanges = _requestStatuses.values
        .where((status) => status == _ExchangeRequestStatus.pending)
        .length;
    final visibleReviews = listings.where((listing) {
      if (_selectedReviewFilter == 'All') return true;
      return _statusLabel(_statusFor(listing)) == _selectedReviewFilter;
    }).toList();

    return LayoutBuilder(
      builder: (context, constraints) {
        final horizontalPadding = constraints.maxWidth < 600 ? 16.0 : 28.0;
        final contentWidth = constraints.maxWidth - horizontalPadding * 2;
        return SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            horizontalPadding,
            22,
            horizontalPadding,
            36,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1320),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildWelcome(context),
                  const SizedBox(height: 22),
                  _buildStatistics(
                    context,
                    contentWidth,
                    members: members,
                    totalListings: listings.length,
                    pendingReviews: pendingReviews,
                    pendingExchanges: pendingExchanges,
                  ),
                  const SizedBox(height: 30),
                  _sectionHeader(
                    context,
                    title: 'Listing approvals',
                    subtitle: 'Review community submissions before publishing.',
                    icon: Icons.fact_check_outlined,
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final filter in _reviewFilters)
                        ChoiceChip(
                          key: ValueKey(
                            'admin-review-filter-${filter.toLowerCase()}',
                          ),
                          label: Text(
                            '$filter ${_reviewCount(listings, filter)}',
                          ),
                          selected: _selectedReviewFilter == filter,
                          onSelected: (_) =>
                              setState(() => _selectedReviewFilter = filter),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (visibleReviews.isEmpty)
                    _emptyMessage(
                      context,
                      'No listings in this review category.',
                    )
                  else
                    for (final listing in visibleReviews) ...[
                      _reviewCard(context, listing),
                      const SizedBox(height: 10),
                    ],
                  const SizedBox(height: 28),
                  _sectionHeader(
                    context,
                    title: 'Exchange requests',
                    subtitle:
                        'Respond to members offering an item in exchange.',
                    icon: Icons.swap_horiz_rounded,
                  ),
                  const SizedBox(height: 14),
                  ..._exchangeRequests(listings).map(
                    (request) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _exchangeRequestCard(context, request),
                    ),
                  ),
                  const SizedBox(height: 20),
                  _sectionHeader(
                    context,
                    title: 'Recent activity',
                    subtitle: 'Local demo events and actions taken here.',
                    icon: Icons.history_rounded,
                    trailing: _activities.any((activity) => !activity.isRead)
                        ? TextButton(
                            key: const ValueKey('admin-mark-activity-read'),
                            onPressed: _markActivitiesRead,
                            child: const Text('Mark all read'),
                          )
                        : null,
                  ),
                  const SizedBox(height: 12),
                  if (_activities.isEmpty)
                    _emptyMessage(context, 'No recent activity.')
                  else
                    for (final activity in _activities) ...[
                      _activityCard(context, activity),
                      const SizedBox(height: 8),
                    ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildWelcome(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [theme.colorScheme.primary, theme.colorScheme.secondary],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 16,
        runSpacing: 12,
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 620),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'COMMUNITY OPERATIONS',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: Colors.white.withValues(alpha: 0.8),
                    letterSpacing: 1.2,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'A healthier loop starts here.',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Review listings, respond to exchanges, and keep your community moving.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: Colors.white.withValues(alpha: 0.9),
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(30),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.storage_rounded, color: Colors.white, size: 18),
                SizedBox(width: 7),
                Text(
                  'LOCAL DEMO DATA',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatistics(
    BuildContext context,
    double availableWidth, {
    required int members,
    required int totalListings,
    required int pendingReviews,
    required int pendingExchanges,
  }) {
    final columns = availableWidth >= 1000
        ? 4
        : availableWidth >= 520
        ? 2
        : 1;
    final spacing = 12.0;
    final cardWidth = (availableWidth - (columns - 1) * spacing) / columns;
    final stats = [
      _AdminStatistic(
        label: 'Community users',
        value: '$members',
        detail: 'Unique sample listing owners',
        icon: Icons.people_alt_outlined,
        color: Theme.of(context).colorScheme.primary,
      ),
      _AdminStatistic(
        label: 'Total listings',
        value: '$totalListings',
        detail: 'Across all categories',
        icon: Icons.inventory_2_outlined,
        color: Theme.of(context).colorScheme.secondary,
      ),
      _AdminStatistic(
        label: 'Pending approval',
        value: '$pendingReviews',
        detail: 'Require moderator review',
        icon: Icons.pending_actions_rounded,
        color: Colors.orange.shade800,
      ),
      _AdminStatistic(
        label: 'Exchange requests',
        value: '$pendingExchanges',
        detail: 'Awaiting a response',
        icon: Icons.swap_horiz_rounded,
        color: Theme.of(context).colorScheme.tertiary,
      ),
    ];

    return Wrap(
      spacing: spacing,
      runSpacing: spacing,
      children: [
        for (final stat in stats)
          SizedBox(width: cardWidth, child: _statCard(context, stat)),
      ],
    );
  }

  Widget _statCard(BuildContext context, _AdminStatistic stat) {
    final theme = Theme.of(context);
    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: theme.colorScheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(17),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: stat.color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(stat.icon, color: stat.color),
                ),
                const Spacer(),
                Text(
                  stat.value,
                  key: ValueKey(
                    'admin-stat-value-${stat.label.toLowerCase().replaceAll(' ', '-')}',
                  ),
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              stat.label,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              stat.detail,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionHeader(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    Widget? trailing,
  }) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: theme.colorScheme.primary),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                subtitle,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        ?trailing,
      ],
    );
  }

  Widget _reviewCard(BuildContext context, MarketplaceListing listing) {
    final theme = Theme.of(context);
    final status = _statusFor(listing);
    final statusColor = _statusColor(theme, status);
    final pending = status == ListingModerationStatus.pending;

    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: theme.colorScheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  backgroundColor: Color(listing.coverColorValue)
                      .withValues(alpha: 0.14),
                  child: Icon(
                    _categoryIcon(listing.category),
                    color: Color(listing.coverColorValue),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        listing.title,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${listing.seller} · ${listing.city} · ${_offerLabel(listing.offer)}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                _statusBadge(context, status, statusColor),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              listing.description,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodyMedium?.copyWith(height: 1.4),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: pending
                  ? [
                      FilledButton.icon(
                        key: ValueKey('approve-listing-${listing.id}'),
                        onPressed: () => _approveListing(listing),
                        icon: const Icon(Icons.check_rounded),
                        label: const Text('Approve'),
                      ),
                      OutlinedButton.icon(
                        key: ValueKey('reject-listing-${listing.id}'),
                        onPressed: () => _rejectListing(listing),
                        icon: const Icon(Icons.close_rounded),
                        label: const Text('Reject'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: theme.colorScheme.error,
                        ),
                      ),
                    ]
                  : [
                      OutlinedButton.icon(
                        key: ValueKey('reopen-listing-${listing.id}'),
                        onPressed: () => _setListingStatus(
                          listing,
                          ListingModerationStatus.pending,
                          'Listing moved back to review',
                          '“${listing.title}” is back in the pending queue.',
                        ),
                        icon: const Icon(Icons.refresh_rounded),
                        label: const Text('Reopen review'),
                      ),
                    ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _exchangeRequestCard(
    BuildContext context,
    _AdminExchangeRequest request,
  ) {
    final theme = Theme.of(context);
    final listing = request.listing;
    final status =
        _requestStatuses[request.id] ?? _ExchangeRequestStatus.pending;
    final isPending = status == _ExchangeRequestStatus.pending;

    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: theme.colorScheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    listing.title,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                _statusBadge(
                  context,
                  isPending
                      ? ListingModerationStatus.pending
                      : status == _ExchangeRequestStatus.accepted
                      ? ListingModerationStatus.approved
                      : ListingModerationStatus.rejected,
                  _statusColor(
                    theme,
                    isPending
                        ? ListingModerationStatus.pending
                        : status == _ExchangeRequestStatus.accepted
                        ? ListingModerationStatus.approved
                        : ListingModerationStatus.rejected,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              'From ${request.requester} · ${request.city}',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              'Offering: ${request.offeredItem}',
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(request.message, style: theme.textTheme.bodySmall),
            if (isPending) ...[
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                children: [
                  FilledButton.icon(
                    key: ValueKey('accept-exchange-${request.id}'),
                    onPressed: () => _respondToRequest(
                      request,
                      _ExchangeRequestStatus.accepted,
                    ),
                    icon: const Icon(Icons.check_rounded),
                    label: const Text('Accept'),
                  ),
                  OutlinedButton.icon(
                    key: ValueKey('decline-exchange-${request.id}'),
                    onPressed: () => _respondToRequest(
                      request,
                      _ExchangeRequestStatus.declined,
                    ),
                    icon: const Icon(Icons.close_rounded),
                    label: const Text('Decline'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: theme.colorScheme.error,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _activityCard(BuildContext context, _AdminActivity activity) {
    final theme = Theme.of(context);
    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      color: activity.isRead
          ? theme.colorScheme.surface
          : theme.colorScheme.secondaryContainer.withValues(alpha: 0.32),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: theme.colorScheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Icon(
              activity.isRead
                  ? Icons.circle_outlined
                  : Icons.fiber_manual_record_rounded,
              size: 15,
              color: activity.isRead
                  ? theme.colorScheme.outline
                  : theme.colorScheme.primary,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    activity.title,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: activity.isRead
                          ? FontWeight.w600
                          : FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    activity.message,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${activity.age} · Sample activity',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            if (!activity.isRead)
              IconButton(
                key: ValueKey('mark-admin-activity-${activity.id}'),
                tooltip: 'Mark activity as read',
                onPressed: () => _markActivityRead(activity),
                icon: const Icon(Icons.done_rounded),
              ),
            IconButton(
              key: ValueKey('dismiss-admin-activity-${activity.id}'),
              tooltip: 'Dismiss activity',
              onPressed: () => _dismissActivity(activity),
              icon: const Icon(Icons.close_rounded),
            ),
          ],
        ),
      ),
    );
  }

  Widget _statusBadge(
    BuildContext context,
    ListingModerationStatus status,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Text(
        _statusLabel(status),
        style: Theme.of(context).textTheme.labelSmall
            ?.copyWith(color: color, fontWeight: FontWeight.w800),
      ),
    );
  }

  Widget _emptyMessage(BuildContext context, String message) {
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Text(message, textAlign: TextAlign.center),
      ),
    );
  }

  ListingModerationStatus _statusFor(MarketplaceListing listing) =>
      _listingStatuses[listing.id] ?? listing.moderationStatus;

  int _reviewCount(List<MarketplaceListing> listings, String filter) {
    if (filter == 'All') return listings.length;
    return listings
        .where((listing) => _statusLabel(_statusFor(listing)) == filter)
        .length;
  }

  String _statusLabel(ListingModerationStatus status) => switch (status) {
    ListingModerationStatus.pending => 'Pending',
    ListingModerationStatus.approved => 'Approved',
    ListingModerationStatus.rejected => 'Rejected',
  };

  Color _statusColor(ThemeData theme, ListingModerationStatus status) =>
      switch (status) {
        ListingModerationStatus.pending => Colors.orange.shade800,
        ListingModerationStatus.approved => Colors.green.shade700,
        ListingModerationStatus.rejected => theme.colorScheme.error,
      };

  String _offerLabel(ListingOffer offer) => switch (offer) {
    ListingOffer.free => 'Free donation',
    ListingOffer.exchange => 'Exchange',
  };

  IconData _categoryIcon(ListingCategory category) => switch (category) {
    ListingCategory.uniform => Icons.checkroom_rounded,
    ListingCategory.textbook => Icons.menu_book_rounded,
    ListingCategory.supplies => Icons.backpack_rounded,
  };

  List<_AdminExchangeRequest> _exchangeRequests(
    List<MarketplaceListing> listings,
  ) {
    final byId = {for (final listing in listings) listing.id: listing};
    final requests = <_AdminExchangeRequest>[];
    final science = byId['science-textbook'];
    final reader = byId['english-reader'];
    if (science != null) {
      requests.add(
        _AdminExchangeRequest(
          id: 'exchange-request-1',
          listing: science,
          requester: 'Meera Shah',
          city: 'Pune',
          offeredItem: 'Grade 8 maths textbook',
          message: 'Good condition, happy to exchange this week.',
        ),
      );
    }
    if (reader != null) {
      requests.add(
        _AdminExchangeRequest(
          id: 'exchange-request-2',
          listing: reader,
          requester: 'Aarav Patel',
          city: 'Pune',
          offeredItem: 'English workbook · Grade 6',
          message: 'I can meet near the school library.',
        ),
      );
    }
    return requests;
  }

  void _approveListing(MarketplaceListing listing) {
    _setListingStatus(
      listing,
      ListingModerationStatus.approved,
      'Listing approved',
      '“${listing.title}” is now approved.',
    );
  }

  Future<void> _rejectListing(MarketplaceListing listing) async {
    var rejectionReason = '';
    final reasonFormKey = GlobalKey<FormState>();
    final reason = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reject listing'),
        content: Form(
          key: reasonFormKey,
          child: TextFormField(
            key: const ValueKey('admin-rejection-reason'),
            onChanged: (value) => rejectionReason = value,
            minLines: 2,
            maxLines: 4,
            decoration: const InputDecoration(
              labelText: 'Reason for rejection',
              hintText: 'Explain what the owner should update.',
            ),
            validator: (value) => value == null || value.trim().isEmpty
                ? 'Add a reason before rejecting.'
                : null,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            key: const ValueKey('confirm-reject-listing'),
            onPressed: () {
              if (!(reasonFormKey.currentState?.validate() ?? false)) return;
              Navigator.of(context).pop(rejectionReason.trim());
            },
            child: const Text('Reject listing'),
          ),
        ],
      ),
    );
    if (reason == null) return;
    _setListingStatus(
      listing,
      ListingModerationStatus.rejected,
      'Listing rejected',
      '“${listing.title}” was rejected: $reason',
    );
  }

  void _setListingStatus(
    MarketplaceListing listing,
    ListingModerationStatus status,
    String activityTitle,
    String activityMessage,
  ) {
    setState(() {
      _listingStatuses[listing.id] = status;
      _addActivity(activityTitle, activityMessage);
    });
  }

  void _respondToRequest(
    _AdminExchangeRequest request,
    _ExchangeRequestStatus status,
  ) {
    setState(() {
      _requestStatuses[request.id] = status;
      final accepted = status == _ExchangeRequestStatus.accepted;
      _addActivity(
        accepted ? 'Exchange request accepted' : 'Exchange request declined',
        '${request.requester}’s request for “${request.listing.title}” was ${accepted ? 'accepted' : 'declined'}.',
      );
    });
  }

  void _addActivity(String title, String message) {
    _activities.insert(
      0,
      _AdminActivity(
        id: 'activity-${DateTime.now().microsecondsSinceEpoch}',
        title: title,
        message: message,
        age: 'Just now',
      ),
    );
  }

  void _markActivityRead(_AdminActivity activity) {
    setState(() => activity.isRead = true);
  }

  void _markActivitiesRead() {
    setState(() {
      for (final activity in _activities) {
        activity.isRead = true;
      }
    });
  }

  void _dismissActivity(_AdminActivity activity) {
    setState(() => _activities.remove(activity));
  }
}

class _AdminStatistic {
  const _AdminStatistic({
    required this.label,
    required this.value,
    required this.detail,
    required this.icon,
    required this.color,
  });

  final String label;
  final String value;
  final String detail;
  final IconData icon;
  final Color color;
}

enum _ExchangeRequestStatus { pending, accepted, declined }

class _AdminExchangeRequest {
  const _AdminExchangeRequest({
    required this.id,
    required this.listing,
    required this.requester,
    required this.city,
    required this.offeredItem,
    required this.message,
  });

  final String id;
  final MarketplaceListing listing;
  final String requester;
  final String city;
  final String offeredItem;
  final String message;
}

class _AdminActivity {
  _AdminActivity({
    required this.id,
    required this.title,
    required this.message,
    required this.age,
    this.isRead = false,
  });

  final String id;
  final String title;
  final String message;
  final String age;
  bool isRead;
}
