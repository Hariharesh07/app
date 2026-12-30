import 'package:material_ui/material_ui.dart';

import '../../domain/entities/marketplace_listing.dart';
import '../../domain/entities/marketplace_request.dart';

class AddListingPage extends StatefulWidget {
  const AddListingPage({
    required this.onPublish,
    this.initialListing,
    this.onCancel,
    super.key,
  });

  final ValueChanged<MarketplaceListing> onPublish;
  final MarketplaceListing? initialListing;
  final VoidCallback? onCancel;

  @override
  State<AddListingPage> createState() => _AddListingPageState();
}

class _AddListingPageState extends State<AddListingPage> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _cityController = TextEditingController();
  final _schoolClassController = TextEditingController();
  final _uniformSizeController = TextEditingController();
  ListingCategory _category = ListingCategory.uniform;
  ListingOffer _offer = ListingOffer.free;
  String _condition = 'Good';

  @override
  void initState() {
    super.initState();
    final listing = widget.initialListing;
    if (listing == null) return;
    _titleController.text = listing.title;
    _descriptionController.text = listing.description;
    _cityController.text = listing.city;
    _schoolClassController.text = listing.schoolClass ?? '';
    _uniformSizeController.text = listing.uniformSize ?? '';
    _category = listing.category;
    _offer = listing.offer;
    _condition = listing.condition;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _cityController.dispose();
    _schoolClassController.dispose();
    _uniformSizeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 620),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  widget.initialListing == null
                      ? 'Give a good thing a new home.'
                      : 'Edit your product',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  widget.initialListing == null
                      ? 'Share a uniform, textbook, or school essential with your community.'
                      : 'Update the details of your uploaded listing.',
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 24),
                _label(context, 'What are you listing?'),
                const SizedBox(height: 8),
                TextFormField(
                  key: const ValueKey('listing-title'),
                  controller: _titleController,
                  textCapitalization: TextCapitalization.sentences,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    hintText: 'e.g. Grade 8 science textbook',
                    prefixIcon: Icon(Icons.sell_outlined),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Add a short title for your listing.';
                    }
                    if (value.trim().length < 3) {
                      return 'Use at least 3 characters for the title.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 18),
                _label(context, 'Category'),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 9,
                  runSpacing: 8,
                  children: [
                    for (final category in ListingCategory.values)
                      ChoiceChip(
                        label: Text(_categoryLabel(category)),
                        selected: _category == category,
                        onSelected: (_) => setState(() => _category = category),
                      ),
                  ],
                ),
                const SizedBox(height: 18),
                _label(context, 'How would you like to share it?'),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 10,
                  runSpacing: 8,
                  children: [
                    ChoiceChip(
                      avatar: const Icon(Icons.volunteer_activism_outlined),
                      label: const Text('Give for free'),
                      selected: _offer == ListingOffer.free,
                      onSelected: (_) =>
                          setState(() => _offer = ListingOffer.free),
                    ),
                    ChoiceChip(
                      avatar: const Icon(Icons.swap_horiz_rounded),
                      label: const Text('Exchange'),
                      selected: _offer == ListingOffer.exchange,
                      onSelected: (_) =>
                          setState(() => _offer = ListingOffer.exchange),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                _label(context, 'A few details'),
                const SizedBox(height: 8),
                TextFormField(
                  key: const ValueKey('listing-description'),
                  controller: _descriptionController,
                  textCapitalization: TextCapitalization.sentences,
                  minLines: 3,
                  maxLines: 5,
                  decoration: const InputDecoration(
                    hintText: 'Describe the condition, size, or edition...',
                    alignLabelWithHint: true,
                  ),
                  validator: (value) {
                    if (value == null || value.trim().length < 10) {
                      return 'Add a few details (at least 10 characters).';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 18),
                _label(context, 'School class (optional)'),
                const SizedBox(height: 8),
                TextFormField(
                  key: const ValueKey('listing-school-class'),
                  controller: _schoolClassController,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    hintText: 'e.g. Grade 8',
                    prefixIcon: Icon(Icons.school_outlined),
                  ),
                ),
                if (_category == ListingCategory.uniform) ...[
                  const SizedBox(height: 18),
                  _label(context, 'Uniform size (optional)'),
                  const SizedBox(height: 8),
                  TextFormField(
                    key: const ValueKey('listing-uniform-size'),
                    controller: _uniformSizeController,
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      hintText: 'e.g. M or 10–12 years',
                      prefixIcon: Icon(Icons.checkroom_outlined),
                    ),
                  ),
                ],
                const SizedBox(height: 18),
                _label(context, 'Condition'),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  key: const ValueKey('listing-condition'),
                  initialValue: _condition,
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.auto_awesome_outlined),
                  ),
                  items: const [
                    DropdownMenuItem(
                      value: 'Like new',
                      child: Text('Like new'),
                    ),
                    DropdownMenuItem(
                      value: 'Very good',
                      child: Text('Very good'),
                    ),
                    DropdownMenuItem(value: 'Good', child: Text('Good')),
                    DropdownMenuItem(value: 'Fair', child: Text('Fair')),
                  ],
                  onChanged: (value) {
                    if (value != null) setState(() => _condition = value);
                  },
                ),
                const SizedBox(height: 18),
                _label(context, 'City'),
                const SizedBox(height: 8),
                TextFormField(
                  key: const ValueKey('listing-city'),
                  controller: _cityController,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.done,
                  decoration: const InputDecoration(
                    hintText: 'Your city',
                    prefixIcon: Icon(Icons.location_on_outlined),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().length < 2) {
                      return 'Enter your city so neighbors can find it.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 24),
                SizedBox(
                  height: 54,
                  child: FilledButton.icon(
                    key: const ValueKey('publish-listing'),
                    onPressed: _publish,
                    icon: Icon(
                      widget.initialListing == null
                          ? Icons.add_rounded
                          : Icons.save_outlined,
                    ),
                    label: Text(
                      widget.initialListing == null
                          ? 'Add listing'
                          : 'Save changes',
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
                if (widget.initialListing != null && widget.onCancel != null)
                  TextButton(
                    key: const ValueKey('cancel-edit-listing'),
                    onPressed: widget.onCancel,
                    child: const Text('Cancel editing'),
                  ),
                const SizedBox(height: 8),
                Text(
                  widget.initialListing == null
                      ? 'Listings are saved for this session only.'
                      : 'Changes are saved for this session only.',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _label(BuildContext context, String label) {
    return Text(
      label,
      style: Theme.of(context).textTheme.labelLarge
          ?.copyWith(fontWeight: FontWeight.w700),
    );
  }

  String _categoryLabel(ListingCategory category) {
    return switch (category) {
      ListingCategory.uniform => 'Uniforms',
      ListingCategory.textbook => 'Textbooks',
      ListingCategory.supplies => 'School supplies',
    };
  }

  void _publish() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    FocusScope.of(context).unfocus();
    widget.onPublish(
      MarketplaceListing(
        id:
            widget.initialListing?.id ??
            'community-${DateTime.now().microsecondsSinceEpoch}',
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        category: _category,
        condition: _condition,
        offer: _offer,
        city: _cityController.text.trim(),
        seller: 'You',
        coverColorValue: 0xFF5C9B72,
        isFeatured: false,
        schoolClass: _schoolClassController.text.trim().isEmpty
            ? null
            : _schoolClassController.text.trim(),
        uniformSize:
            _category == ListingCategory.uniform &&
                _uniformSizeController.text.trim().isNotEmpty
            ? _uniformSizeController.text.trim()
            : null,
        moderationStatus:
            widget.initialListing?.moderationStatus ??
            ListingModerationStatus.pending,
        isAvailable: widget.initialListing?.isAvailable ?? true,
      ),
    );
  }
}

class MyRequestsPage extends StatelessWidget {
  const MyRequestsPage({
    required this.requests,
    required this.onExplore,
    super.key,
  });

  final List<MarketplaceRequest> requests;
  final VoidCallback onExplore;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: requests.isEmpty
              ? Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 92,
                      height: 92,
                      decoration: BoxDecoration(
                        color: theme.colorScheme.secondaryContainer,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.inbox_rounded,
                        size: 44,
                        color: theme.colorScheme.secondary,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'Your requests live here.',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'When you ask about an item or exchange, you’ll see it here.',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 20),
                    FilledButton.icon(
                      onPressed: onExplore,
                      icon: const Icon(Icons.search_rounded),
                      label: const Text('Explore listings'),
                    ),
                  ],
                )
              : ListView.separated(
                  shrinkWrap: true,
                  itemCount: requests.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final request = requests[index];
                    final listing = request.listing;
                    final isExchange = listing.offer == ListingOffer.exchange;
                    return Card(
                      color: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                        side: BorderSide(
                          color: theme.colorScheme.outlineVariant,
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                CircleAvatar(
                                  backgroundColor:
                                      theme.colorScheme.secondaryContainer,
                                  child: Icon(
                                    isExchange
                                        ? Icons.swap_horiz_rounded
                                        : Icons.volunteer_activism_rounded,
                                    color: theme.colorScheme.secondary,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    isExchange
                                        ? 'Exchange request'
                                        : 'Free donation request',
                                    style: theme.textTheme.labelLarge?.copyWith(
                                      color: theme.colorScheme.primary,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                const Icon(
                                  Icons.check_circle_outline_rounded,
                                  size: 19,
                                ),
                                const SizedBox(width: 5),
                                const Text('Sent'),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Text(
                              listing.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${listing.condition} · ${listing.city} · Offered by ${listing.seller}',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Saved on device · ${isExchange ? 'Exchange' : 'Donation'} · ${listing.city}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                            const Divider(height: 20),
                            Text('Requested by ${request.requesterName}'),
                            Text(
                              '${request.requesterEmail} · ${request.requesterPhone}',
                              style: theme.textTheme.bodySmall,
                            ),
                            Text(
                              'Requester city: ${request.requesterCity}',
                              style: theme.textTheme.bodySmall,
                            ),
                            if (request.offeredItemTitle != null) ...[
                              const SizedBox(height: 8),
                              Text(
                                'Offering: ${request.offeredItemTitle}',
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              if (request.offeredItemDetails != null)
                                Text(
                                  request.offeredItemDetails!,
                                  style: theme.textTheme.bodySmall,
                                ),
                            ],
                            if (request.message.isNotEmpty) ...[
                              const SizedBox(height: 8),
                              Text(
                                'Message: ${request.message}',
                                style: theme.textTheme.bodySmall,
                              ),
                            ],
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ),
    );
  }
}

class ProfilePage extends StatelessWidget {
  const ProfilePage({
    required this.savedCount,
    required this.listingCount,
    required this.requestCount,
    required this.onManageProducts,
    super.key,
  });

  final int savedCount;
  final int listingCount;
  final int requestCount;
  final VoidCallback onManageProducts;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Column(
            children: [
              CircleAvatar(
                radius: 42,
                backgroundColor: theme.colorScheme.secondaryContainer,
                child: Icon(
                  Icons.person_rounded,
                  size: 42,
                  color: theme.colorScheme.secondary,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Your ShelfLoop profile',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Your community activity on this device',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: _ProfileStat(label: 'Saved', value: savedCount),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _ProfileStat(label: 'Listings', value: listingCount),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _ProfileStat(label: 'Requests', value: requestCount),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  key: const ValueKey('open-my-products'),
                  onPressed: onManageProducts,
                  icon: const Icon(Icons.inventory_2_outlined),
                  label: const Text('Manage my products'),
                ),
              ),
              const SizedBox(height: 20),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: theme.colorScheme.outlineVariant),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.info_outline_rounded,
                      color: theme.colorScheme.primary,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Sign-in and profile sync will be available when an account service is connected.',
                        style: theme.textTheme.bodyMedium,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class MyProductsPage extends StatefulWidget {
  const MyProductsPage({
    required this.products,
    required this.onBack,
    required this.onAddProduct,
    required this.onEdit,
    required this.onDelete,
    required this.onAvailabilityChanged,
    super.key,
  });

  final List<MarketplaceListing> products;
  final VoidCallback onBack;
  final VoidCallback onAddProduct;
  final ValueChanged<MarketplaceListing> onEdit;
  final ValueChanged<MarketplaceListing> onDelete;
  final void Function(MarketplaceListing, bool) onAvailabilityChanged;

  @override
  State<MyProductsPage> createState() => _MyProductsPageState();
}

class _MyProductsPageState extends State<MyProductsPage> {
  ListingModerationStatus? _statusFilter;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final filteredProducts = widget.products
        .where(
          (product) =>
              _statusFilter == null ||
              product.moderationStatus == _statusFilter,
        )
        .toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 820),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  IconButton(
                    key: const ValueKey('my-products-back'),
                    tooltip: 'Back to profile',
                    onPressed: widget.onBack,
                    icon: const Icon(Icons.arrow_back_rounded),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'My products',
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  FilledButton.icon(
                    key: const ValueKey('add-my-product'),
                    onPressed: widget.onAddProduct,
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('Add product'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'Manage your uploads and check their review status.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 20),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _statusChip(
                    context,
                    label: 'All',
                    status: null,
                    count: widget.products.length,
                  ),
                  for (final status in ListingModerationStatus.values)
                    _statusChip(
                      context,
                      label: _statusLabel(status),
                      status: status,
                      count: widget.products
                          .where(
                            (product) => product.moderationStatus == status,
                          )
                          .length,
                    ),
                ],
              ),
              const SizedBox(height: 18),
              if (filteredProducts.isEmpty)
                _emptyState(context)
              else
                for (final product in filteredProducts) ...[
                  _productCard(context, product),
                  const SizedBox(height: 12),
                ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _statusChip(
    BuildContext context, {
    required String label,
    required ListingModerationStatus? status,
    required int count,
  }) {
    final selected = _statusFilter == status;
    return FilterChip(
      key: ValueKey('product-status-filter-${status?.name ?? 'all'}'),
      label: Text('$label $count'),
      selected: selected,
      onSelected: (_) => setState(() => _statusFilter = status),
    );
  }

  Widget _productCard(BuildContext context, MarketplaceListing product) {
    final theme = Theme.of(context);

    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      color: theme.colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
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
                  backgroundColor: Color(product.coverColorValue)
                      .withValues(alpha: 0.16),
                  child: Icon(
                    _categoryIcon(product.category),
                    color: Color(product.coverColorValue),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        product.title,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${_categoryLabel(product.category)} · ${product.city}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                _statusBadge(context, product.moderationStatus),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              product.description,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 12),
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 12,
              runSpacing: 8,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      product.isAvailable
                          ? Icons.check_circle_outline_rounded
                          : Icons.pause_circle_outline_rounded,
                      size: 19,
                      color: product.isAvailable
                          ? theme.colorScheme.primary
                          : theme.colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: 6),
                    Text(product.isAvailable ? 'Available' : 'Unavailable'),
                    Switch.adaptive(
                      key: ValueKey('product-availability-${product.id}'),
                      value: product.isAvailable,
                      onChanged: (value) =>
                          widget.onAvailabilityChanged(product, value),
                    ),
                  ],
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      key: ValueKey('edit-product-${product.id}'),
                      tooltip: 'Edit ${product.title}',
                      onPressed: () => widget.onEdit(product),
                      icon: const Icon(Icons.edit_outlined),
                    ),
                    IconButton(
                      key: ValueKey('delete-product-${product.id}'),
                      tooltip: 'Delete ${product.title}',
                      onPressed: () => _confirmDelete(context, product),
                      color: theme.colorScheme.error,
                      icon: const Icon(Icons.delete_outline_rounded),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _statusBadge(BuildContext context, ListingModerationStatus status) {
    final color = _statusColor(status);
    return Container(
      key: ValueKey('product-status-${status.name}'),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Text(
        _statusLabel(status),
        style: Theme.of(context).textTheme.labelMedium
            ?.copyWith(color: color, fontWeight: FontWeight.w700),
      ),
    );
  }

  Widget _emptyState(BuildContext context) {
    final theme = Theme.of(context);
    final isFiltered = _statusFilter != null;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 44),
      child: Column(
        children: [
          Icon(
            isFiltered
                ? Icons.filter_list_off_rounded
                : Icons.inventory_2_outlined,
            size: 42,
            color: theme.colorScheme.secondary,
          ),
          const SizedBox(height: 12),
          Text(
            isFiltered
                ? 'No ${_statusLabel(_statusFilter!).toLowerCase()} products.'
                : 'No products uploaded yet.',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          if (!isFiltered) ...[
            const SizedBox(height: 8),
            Text(
              'Your new listings will appear here as Pending.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: widget.onAddProduct,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Add your first product'),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    MarketplaceListing product,
  ) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete product?'),
        content: Text('“${product.title}” will be removed from your uploads.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Keep product'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (shouldDelete == true) widget.onDelete(product);
  }

  String _statusLabel(ListingModerationStatus status) => switch (status) {
    ListingModerationStatus.pending => 'Pending',
    ListingModerationStatus.approved => 'Approved',
    ListingModerationStatus.rejected => 'Rejected',
  };

  Color _statusColor(ListingModerationStatus status) => switch (status) {
    ListingModerationStatus.pending => Colors.orange.shade800,
    ListingModerationStatus.approved => Colors.green.shade700,
    ListingModerationStatus.rejected => Colors.red.shade700,
  };

  String _categoryLabel(ListingCategory category) => switch (category) {
    ListingCategory.uniform => 'Uniform',
    ListingCategory.textbook => 'Textbook',
    ListingCategory.supplies => 'School supplies',
  };

  IconData _categoryIcon(ListingCategory category) => switch (category) {
    ListingCategory.uniform => Icons.checkroom_rounded,
    ListingCategory.textbook => Icons.menu_book_rounded,
    ListingCategory.supplies => Icons.backpack_rounded,
  };
}

class _ProfileStat extends StatelessWidget {
  const _ProfileStat({required this.label, required this.value});

  final String label;
  final int value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Column(
        children: [
          Text(
            '$value',
            style: theme.textTheme.titleLarge?.copyWith(
              color: theme.colorScheme.primary,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 3),
          Text(label, style: theme.textTheme.labelMedium),
        ],
      ),
    );
  }
}
