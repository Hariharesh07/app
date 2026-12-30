import 'package:material_ui/material_ui.dart';

import '../../../shelf/domain/entities/marketplace_listing.dart';
import '../../../shelf/domain/usecases/get_marketplace_listings.dart';

enum _AdminSection { overview, approvals, users, reports }

enum _AdminReportType { complaint, product }

enum _AdminReportStatus { open, resolved }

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
  final Set<String> _removedProductIds = {};
  final Map<String, _ExchangeRequestStatus> _requestStatuses = {
    'exchange-request-1': _ExchangeRequestStatus.pending,
    'exchange-request-2': _ExchangeRequestStatus.pending,
  };
  final List<_AdminUser> _users = [
    _AdminUser(
      id: 'ananya',
      name: 'Ananya Rao',
      email: 'ananya@shelfloop.com',
      phone: '+91 98765 43210',
      city: 'Pune',
      joined: 'Joined Jan 2026',
      listingCount: 1,
    ),
    _AdminUser(
      id: 'rohan',
      name: 'Rohan Mehta',
      email: 'rohan@shelfloop.com',
      phone: '+91 98765 43211',
      city: 'Pune',
      joined: 'Joined Feb 2026',
      listingCount: 1,
    ),
    _AdminUser(
      id: 'meera',
      name: 'Meera Shah',
      email: 'meera@shelfloop.com',
      phone: '+91 98765 43212',
      city: 'Mumbai',
      joined: 'Joined Mar 2026',
      listingCount: 1,
    ),
    _AdminUser(
      id: 'kabir',
      name: 'Kabir Nair',
      email: 'kabir@shelfloop.com',
      phone: '+91 98765 43213',
      city: 'Pune',
      joined: 'Joined Mar 2026',
      listingCount: 1,
    ),
    _AdminUser(
      id: 'isha',
      name: 'Isha Verma',
      email: 'isha@shelfloop.com',
      phone: '+91 98765 43214',
      city: 'Bengaluru',
      joined: 'Joined Apr 2026',
      listingCount: 1,
    ),
    _AdminUser(
      id: 'dev',
      name: 'Dev Patel',
      email: 'dev@shelfloop.com',
      phone: '+91 98765 43215',
      city: 'Mumbai',
      joined: 'Joined May 2026',
      listingCount: 1,
    ),
    _AdminUser(
      id: 'sana',
      name: 'Sana Khan',
      email: 'sana@shelfloop.com',
      phone: '+91 98765 43216',
      city: 'Delhi',
      joined: 'Joined May 2026',
      listingCount: 1,
    ),
  ];
  final List<_AdminReport> _reports = [
    _AdminReport(
      id: 'complaint-handoff',
      type: _AdminReportType.complaint,
      title: 'Unclear hand-off arrangements',
      reporter: 'Nila Student',
      email: 'nila@example.com',
      detail: 'The other member did not confirm a public pickup location after several messages.',
      age: 'Today · 9:20 AM',
    ),
    _AdminReport(
      id: 'complaint-account',
      type: _AdminReportType.complaint,
      title: 'Repeated unwanted messages',
      reporter: 'Ravi Reader',
      email: 'ravi@example.com',
      detail:
          'I received repeated messages after asking to stop the conversation.',
      age: 'Yesterday · 4:10 PM',
    ),
    _AdminReport(
      id: 'product-uniform',
      type: _AdminReportType.product,
      title: 'Navy school sweater',
      reporter: 'Meera Shah',
      email: 'meera@shelfloop.com',
      detail: 'The item condition may not match the listing description. Please review before keeping it visible.',
      age: 'Today · 8:45 AM',
      listingId: 'uniform-sweater',
    ),
  ];
  final List<_AdminFeedback> _feedback = [
    _AdminFeedback(
      id: 'feedback-kind-handoff',
      name: 'Nila Student',
      rating: 5,
      comment: 'Friendly hand-off and the uniform was exactly as described.',
      age: 'Today',
    ),
    _AdminFeedback(
      id: 'feedback-books',
      name: 'Ravi Reader',
      rating: 4,
      comment: 'Great textbook exchange. Pickup details could be clearer.',
      age: 'Yesterday',
    ),
    _AdminFeedback(
      id: 'feedback-donation',
      name: 'Aarav Patel',
      rating: 3,
      comment: 'Helpful community, but the response took a few days.',
      age: '2 days ago',
    ),
  ];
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
  _AdminSection _selectedSection = _AdminSection.overview;
  final TextEditingController _userSearchController = TextEditingController();
  String _selectedUserFilter = 'All';
  String _selectedReportFilter = 'Complaints';

  @override
  void dispose() {
    _userSearchController.dispose();
    super.dispose();
  }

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
    final members = _users.length;
    final pendingReviews = listings
        .where(
          (listing) => _statusFor(listing) == ListingModerationStatus.pending,
        )
        .length;
    final pendingExchanges = _requestStatuses.values
        .where((status) => status == _ExchangeRequestStatus.pending)
        .length;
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
                    totalListings: listings.length - _removedProductIds.length,
                    pendingReviews: pendingReviews,
                    pendingExchanges: pendingExchanges,
                  ),
                  const SizedBox(height: 24),
                  _buildAdminNavigation(context),
                  const SizedBox(height: 20),
                  switch (_selectedSection) {
                    _AdminSection.overview => _buildOverview(context, listings),
                    _AdminSection.approvals => _buildProductApprovals(
                      context,
                      listings,
                    ),
                    _AdminSection.users => _buildUserManagement(context),
                    _AdminSection.reports => _buildReportsAndReviews(context),
                  },
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildAdminNavigation(BuildContext context) {
    final sections = {
      _AdminSection.overview: 'Overview',
      _AdminSection.approvals: 'Product approvals',
      _AdminSection.users: 'Users',
      _AdminSection.reports: 'Reports & reviews',
    };

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final section in _AdminSection.values)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                key: ValueKey('admin-section-${section.name}'),
                label: Text(sections[section]!),
                selected: _selectedSection == section,
                onSelected: (_) => setState(() => _selectedSection = section),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildOverview(
    BuildContext context,
    List<MarketplaceListing> listings,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _sectionHeader(
          context,
          title: 'Exchange requests',
          subtitle: 'Respond to members offering an item in exchange.',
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
    );
  }

  Widget _buildProductApprovals(
    BuildContext context,
    List<MarketplaceListing> listings,
  ) {
    final visibleReviews = listings.where((listing) {
      if (_selectedReviewFilter == 'All') return true;
      return _statusLabel(_statusFor(listing)) == _selectedReviewFilter;
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _sectionHeader(
          context,
          title: 'Product approvals',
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
                key: ValueKey('admin-review-filter-${filter.toLowerCase()}'),
                label: Text('$filter ${_reviewCount(listings, filter)}'),
                selected: _selectedReviewFilter == filter,
                onSelected: (_) =>
                    setState(() => _selectedReviewFilter = filter),
              ),
          ],
        ),
        const SizedBox(height: 12),
        if (visibleReviews.isEmpty)
          _emptyMessage(context, 'No listings in this review category.')
        else
          for (final listing in visibleReviews) ...[
            _reviewCard(context, listing),
            const SizedBox(height: 10),
          ],
      ],
    );
  }

  Widget _buildUserManagement(BuildContext context) {
    final theme = Theme.of(context);
    final query = _userSearchController.text.trim().toLowerCase();
    final filteredUsers = _users.where((user) {
      final matchesQuery =
          query.isEmpty ||
          user.name.toLowerCase().contains(query) ||
          user.email.toLowerCase().contains(query) ||
          user.city.toLowerCase().contains(query);
      final matchesStatus = switch (_selectedUserFilter) {
        'Active' => !user.isSuspended,
        'Suspended' => user.isSuspended,
        _ => true,
      };
      return matchesQuery && matchesStatus;
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _sectionHeader(
          context,
          title: 'User management',
          subtitle: 'Search profiles and manage community account access.',
          icon: Icons.manage_accounts_outlined,
        ),
        const SizedBox(height: 14),
        TextField(
          key: const ValueKey('admin-user-search'),
          controller: _userSearchController,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            hintText: 'Search name, email, or city',
            prefixIcon: const Icon(Icons.search_rounded),
            suffixIcon: _userSearchController.text.isEmpty
                ? null
                : IconButton(
                    key: const ValueKey('clear-admin-user-search'),
                    tooltip: 'Clear search',
                    onPressed: () {
                      _userSearchController.clear();
                      setState(() {});
                    },
                    icon: const Icon(Icons.close_rounded),
                  ),
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          children: [
            for (final filter in ['All', 'Active', 'Suspended'])
              ChoiceChip(
                key: ValueKey('admin-user-filter-${filter.toLowerCase()}'),
                label: Text('$filter ${_userCount(filter)}'),
                selected: _selectedUserFilter == filter,
                onSelected: (_) => setState(() => _selectedUserFilter = filter),
              ),
          ],
        ),
        const SizedBox(height: 12),
        if (filteredUsers.isEmpty)
          _emptyMessage(context, 'No users match that search.')
        else
          for (final user in filteredUsers) ...[
            _userCard(context, user),
            const SizedBox(height: 10),
          ],
        const SizedBox(height: 8),
        Text(
          'Demo profile data is stored locally for this session.',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _userCard(BuildContext context, _AdminUser user) {
    final theme = Theme.of(context);
    final statusColor = user.isSuspended
        ? theme.colorScheme.error
        : Colors.green.shade700;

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
                  backgroundColor: theme.colorScheme.secondaryContainer,
                  child: Text(
                    user.name
                        .split(' ')
                        .map((part) => part[0])
                        .take(2)
                        .join()
                        .toUpperCase(),
                    style: TextStyle(
                      color: theme.colorScheme.onSecondaryContainer,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user.name,
                        key: ValueKey('admin-user-name-${user.id}'),
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        user.email,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Text(
                    user.isSuspended ? 'Suspended' : 'Active',
                    key: ValueKey('admin-user-status-${user.id}'),
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: statusColor,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 16,
              runSpacing: 6,
              children: [
                _userDetail(Icons.location_on_outlined, user.city),
                _userDetail(
                  Icons.inventory_2_outlined,
                  '${user.listingCount} listings',
                ),
                _userDetail(Icons.calendar_month_outlined, user.joined),
                _userDetail(Icons.phone_outlined, user.phone),
              ],
            ),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerRight,
              child: user.isSuspended
                  ? FilledButton.icon(
                      key: ValueKey('activate-user-${user.id}'),
                      onPressed: () => _setUserSuspended(user, false),
                      icon: const Icon(Icons.lock_open_rounded),
                      label: const Text('Activate'),
                    )
                  : OutlinedButton.icon(
                      key: ValueKey('suspend-user-${user.id}'),
                      onPressed: () => _confirmSuspendUser(user),
                      icon: const Icon(Icons.block_rounded),
                      label: const Text('Suspend'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: theme.colorScheme.error,
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _userDetail(IconData icon, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [Icon(icon, size: 16), const SizedBox(width: 5), Text(text)],
    );
  }

  int _userCount(String filter) => _users
      .where(
        (user) => switch (filter) {
          'Active' => !user.isSuspended,
          'Suspended' => user.isSuspended,
          _ => true,
        },
      )
      .length;

  Widget _buildReportsAndReviews(BuildContext context) {
    final filterOptions = {
      'Complaints': _reports
          .where((report) => report.type == _AdminReportType.complaint)
          .length,
      'Reported products': _reports
          .where((report) => report.type == _AdminReportType.product)
          .length,
      'Feedback & ratings': _feedback.length,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _sectionHeader(
          context,
          title: 'Reports & reviews',
          subtitle: 'Investigate complaints and moderate community content.',
          icon: Icons.rate_review_outlined,
        ),
        const SizedBox(height: 14),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final option in filterOptions.entries)
              ChoiceChip(
                key: ValueKey(
                  'admin-report-filter-${option.key.toLowerCase().replaceAll(RegExp(r'[^a-z]+'), '-')}',
                ),
                label: Text('${option.key} ${option.value}'),
                selected: _selectedReportFilter == option.key,
                onSelected: (_) =>
                    setState(() => _selectedReportFilter = option.key),
              ),
          ],
        ),
        const SizedBox(height: 14),
        if (_selectedReportFilter == 'Feedback & ratings')
          if (_feedback.isEmpty)
            _emptyMessage(context, 'No feedback has been submitted.')
          else
            for (final feedback in _feedback) ...[
              _feedbackCard(context, feedback),
              const SizedBox(height: 10),
            ]
        else
          ..._reportsForSelectedFilter().map(
            (report) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _reportCard(context, report),
            ),
          ),
      ],
    );
  }

  List<_AdminReport> _reportsForSelectedFilter() => _reports
      .where(
        (report) => _selectedReportFilter == 'Complaints'
            ? report.type == _AdminReportType.complaint
            : report.type == _AdminReportType.product,
      )
      .toList();

  Widget _reportCard(BuildContext context, _AdminReport report) {
    final theme = Theme.of(context);
    final isProduct = report.type == _AdminReportType.product;
    final isResolved = report.status == _AdminReportStatus.resolved;

    return Card(
      key: ValueKey('admin-report-${report.id}'),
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
                    report.title,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                _reportStatusBadge(context, report.status),
              ],
            ),
            const SizedBox(height: 5),
            Text(
              '${isProduct ? 'Reported product' : 'Complaint'} · ${report.age}',
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '${report.reporter} · ${report.email}',
              style: theme.textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            Text(report.detail),
            if (isProduct) ...[
              const SizedBox(height: 8),
              Text(
                report.isProductRemoved
                    ? 'Product moderation: Removed from listings'
                    : 'Product moderation: Visible',
                key: ValueKey('reported-product-state-${report.id}'),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: report.isProductRemoved
                      ? theme.colorScheme.error
                      : theme.colorScheme.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: isProduct
                  ? _productReportActions(report, isResolved)
                  : [
                      if (isResolved)
                        OutlinedButton.icon(
                          key: ValueKey('reopen-report-${report.id}'),
                          onPressed: () => _setReportStatus(
                            report,
                            _AdminReportStatus.open,
                            'Complaint reopened',
                          ),
                          icon: const Icon(Icons.refresh_rounded),
                          label: const Text('Reopen complaint'),
                        )
                      else
                        FilledButton.icon(
                          key: ValueKey('resolve-report-${report.id}'),
                          onPressed: () => _setReportStatus(
                            report,
                            _AdminReportStatus.resolved,
                            'Complaint resolved',
                          ),
                          icon: const Icon(Icons.check_rounded),
                          label: const Text('Resolve complaint'),
                        ),
                    ],
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _productReportActions(_AdminReport report, bool isResolved) {
    if (report.isProductRemoved) {
      return [
        FilledButton.icon(
          key: ValueKey('restore-reported-product-${report.id}'),
          onPressed: () => _moderateReportedProduct(report, remove: false),
          icon: const Icon(Icons.restore_rounded),
          label: const Text('Restore product'),
        ),
      ];
    }
    if (isResolved) {
      return [
        OutlinedButton.icon(
          key: ValueKey('reopen-report-${report.id}'),
          onPressed: () => _setReportStatus(
            report,
            _AdminReportStatus.open,
            'Product report reopened',
          ),
          icon: const Icon(Icons.refresh_rounded),
          label: const Text('Reopen report'),
        ),
      ];
    }
    return [
      FilledButton.icon(
        key: ValueKey('remove-reported-product-${report.id}'),
        onPressed: () => _moderateReportedProduct(report, remove: true),
        icon: const Icon(Icons.remove_circle_outline_rounded),
        label: const Text('Remove product'),
        style: FilledButton.styleFrom(
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      ),
      OutlinedButton.icon(
        key: ValueKey('keep-reported-product-${report.id}'),
        onPressed: () => _setReportStatus(
          report,
          _AdminReportStatus.resolved,
          'Reported product reviewed',
        ),
        icon: const Icon(Icons.check_rounded),
        label: const Text('Keep listing'),
      ),
    ];
  }

  Widget _feedbackCard(BuildContext context, _AdminFeedback feedback) {
    final theme = Theme.of(context);
    return Card(
      key: ValueKey('admin-feedback-${feedback.id}'),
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
                    feedback.name,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                Text(feedback.age, style: theme.textTheme.labelSmall),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                for (var index = 0; index < 5; index++)
                  Icon(
                    index < feedback.rating
                        ? Icons.star_rounded
                        : Icons.star_outline_rounded,
                    size: 19,
                    color: Colors.amber.shade800,
                  ),
                const SizedBox(width: 6),
                Text('${feedback.rating}.0'),
                if (feedback.isReviewed) ...[
                  const SizedBox(width: 8),
                  const Chip(
                    visualDensity: VisualDensity.compact,
                    label: Text('Reviewed'),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 8),
            Text(
              feedback.isHidden
                  ? 'Feedback hidden by moderator.'
                  : feedback.comment,
              key: ValueKey('feedback-comment-${feedback.id}'),
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              children: [
                if (!feedback.isReviewed)
                  OutlinedButton.icon(
                    key: ValueKey('review-feedback-${feedback.id}'),
                    onPressed: () => _markFeedbackReviewed(feedback),
                    icon: const Icon(Icons.done_all_rounded),
                    label: const Text('Mark reviewed'),
                  ),
                OutlinedButton.icon(
                  key: ValueKey('toggle-feedback-${feedback.id}'),
                  onPressed: () => _toggleFeedbackHidden(feedback),
                  icon: Icon(
                    feedback.isHidden
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                  ),
                  label: Text(
                    feedback.isHidden ? 'Show feedback' : 'Hide feedback',
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _reportStatusBadge(BuildContext context, _AdminReportStatus status) {
    final resolved = status == _AdminReportStatus.resolved;
    final color = resolved ? Colors.green.shade700 : Colors.orange.shade800;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Text(
        resolved ? 'Resolved' : 'Open',
        style: Theme.of(context).textTheme.labelSmall
            ?.copyWith(color: color, fontWeight: FontWeight.w800),
      ),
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

  Future<void> _confirmSuspendUser(_AdminUser user) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Suspend account?'),
        content: Text(
          '${user.name} will no longer be able to use community features.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            key: const ValueKey('confirm-suspend-user'),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Suspend account'),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;
    _setUserSuspended(user, true);
  }

  void _setUserSuspended(_AdminUser user, bool suspended) {
    setState(() {
      user.isSuspended = suspended;
      _addActivity(
        suspended ? 'User account suspended' : 'User account activated',
        '${user.name}’s account was ${suspended ? 'suspended' : 'activated'}.',
      );
    });
  }

  void _setReportStatus(
    _AdminReport report,
    _AdminReportStatus status,
    String activityTitle,
  ) {
    setState(() {
      report.status = status;
      _addActivity(
        activityTitle,
        '${report.title} was marked ${status == _AdminReportStatus.resolved ? 'resolved' : 'open'}.',
      );
    });
  }

  void _moderateReportedProduct(_AdminReport report, {required bool remove}) {
    setState(() {
      report.isProductRemoved = remove;
      report.status = remove
          ? _AdminReportStatus.resolved
          : _AdminReportStatus.open;
      final listingId = report.listingId;
      if (listingId != null) {
        if (remove) {
          _removedProductIds.add(listingId);
          _listingStatuses[listingId] = ListingModerationStatus.rejected;
        } else {
          _removedProductIds.remove(listingId);
          _listingStatuses[listingId] = ListingModerationStatus.approved;
        }
      }
      _addActivity(
        remove ? 'Reported product removed' : 'Reported product restored',
        '“${report.title}” was ${remove ? 'removed from' : 'restored to'} marketplace listings.',
      );
    });
  }

  void _markFeedbackReviewed(_AdminFeedback feedback) {
    setState(() {
      feedback.isReviewed = true;
      _addActivity(
        'Feedback reviewed',
        '${feedback.name}’s rating and feedback were reviewed.',
      );
    });
  }

  void _toggleFeedbackHidden(_AdminFeedback feedback) {
    setState(() {
      feedback.isHidden = !feedback.isHidden;
      _addActivity(
        feedback.isHidden ? 'Feedback hidden' : 'Feedback restored',
        'Feedback from ${feedback.name} was ${feedback.isHidden ? 'hidden' : 'restored'}.',
      );
    });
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

class _AdminUser {
  _AdminUser({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.city,
    required this.joined,
    required this.listingCount,
  }) : isSuspended = false;

  final String id;
  final String name;
  final String email;
  final String phone;
  final String city;
  final String joined;
  final int listingCount;
  bool isSuspended;
}

class _AdminReport {
  _AdminReport({
    required this.id,
    required this.type,
    required this.title,
    required this.reporter,
    required this.email,
    required this.detail,
    required this.age,
    this.listingId,
  }) : status = _AdminReportStatus.open,
       isProductRemoved = false;

  final String id;
  final _AdminReportType type;
  final String title;
  final String reporter;
  final String email;
  final String detail;
  final String age;
  final String? listingId;
  _AdminReportStatus status;
  bool isProductRemoved;
}

class _AdminFeedback {
  _AdminFeedback({
    required this.id,
    required this.name,
    required this.rating,
    required this.comment,
    required this.age,
  }) : isReviewed = false,
       isHidden = false;

  final String id;
  final String name;
  final int rating;
  final String comment;
  final String age;
  bool isReviewed;
  bool isHidden;
}
