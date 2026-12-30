import 'package:material_ui/material_ui.dart';

import '../../domain/entities/marketplace_listing.dart';

class AddListingPage extends StatefulWidget {
  const AddListingPage({required this.onPublish, super.key});

  final ValueChanged<MarketplaceListing> onPublish;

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
                  'Give a good thing a new home.',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Share a uniform, textbook, or school essential with your community.',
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
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('Add listing'),
                    style: FilledButton.styleFrom(
                      backgroundColor: theme.colorScheme.primary,
                      foregroundColor: theme.colorScheme.onPrimary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Listings are saved for this session only.',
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
        id: 'community-${DateTime.now().microsecondsSinceEpoch}',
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

  final List<MarketplaceListing> requests;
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
                    final listing = requests[index];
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
                            CircleAvatar(
                              backgroundColor:
                                  theme.colorScheme.secondaryContainer,
                              child: Icon(
                                listing.offer == ListingOffer.free
                                    ? Icons.volunteer_activism_rounded
                                    : Icons.swap_horiz_rounded,
                                color: theme.colorScheme.secondary,
                              ),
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
                              'Saved on device · ${listing.city}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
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
    super.key,
  });

  final int savedCount;
  final int listingCount;
  final int requestCount;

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
