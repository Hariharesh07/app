import 'package:material_ui/material_ui.dart';

import '../../domain/entities/marketplace_listing.dart';
import '../../domain/entities/marketplace_request.dart';

class RequestFormPage extends StatefulWidget {
  const RequestFormPage({
    required this.listing,
    required this.onSubmit,
    required this.onViewRequests,
    required this.onContinueBrowsing,
    super.key,
  });

  final MarketplaceListing listing;
  final ValueChanged<MarketplaceRequest> onSubmit;
  final VoidCallback onViewRequests;
  final VoidCallback onContinueBrowsing;

  @override
  State<RequestFormPage> createState() => _RequestFormPageState();
}

class _RequestFormPageState extends State<RequestFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _cityController = TextEditingController();
  final _messageController = TextEditingController();
  final _offeredTitleController = TextEditingController();
  final _offeredDetailsController = TextEditingController();

  bool get _isExchange => widget.listing.offer == ListingOffer.exchange;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _cityController.dispose();
    _messageController.dispose();
    _offeredTitleController.dispose();
    _offeredDetailsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final title = _isExchange ? 'Request an exchange' : 'Request a donation';

    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Form(
              key: _formKey,
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      _isExchange
                          ? 'Share what you can offer.'
                          : 'Tell the owner how to reach you.',
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _isExchange
                          ? 'Review the item and add details about your exchange.'
                          : 'This item is free. Add your contact details to send a request.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 20),
                    _productSummary(context, widget.listing),
                    if (_isExchange) ...[
                      const SizedBox(height: 24),
                      _sectionHeading(context, 'What can you offer?'),
                      const SizedBox(height: 10),
                      TextFormField(
                        key: const ValueKey('request-offered-title'),
                        controller: _offeredTitleController,
                        textCapitalization: TextCapitalization.sentences,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          labelText: 'Item you can exchange',
                          hintText: 'e.g. Grade 8 maths textbook',
                          prefixIcon: Icon(Icons.swap_horiz_rounded),
                        ),
                        validator: (value) {
                          if (!_isExchange) return null;
                          if (value == null || value.trim().length < 3) {
                            return 'Add the item you can offer in exchange.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        key: const ValueKey('request-offered-details'),
                        controller: _offeredDetailsController,
                        textCapitalization: TextCapitalization.sentences,
                        minLines: 2,
                        maxLines: 4,
                        decoration: const InputDecoration(
                          labelText: 'Exchange item details',
                          hintText: 'Share its class, edition, and condition.',
                          alignLabelWithHint: true,
                        ),
                        validator: (value) {
                          if (!_isExchange) return null;
                          if (value == null || value.trim().length < 8) {
                            return 'Add a few details about your exchange item.';
                          }
                          return null;
                        },
                      ),
                    ],
                    const SizedBox(height: 24),
                    _sectionHeading(context, 'Your contact details'),
                    const SizedBox(height: 10),
                    TextFormField(
                      key: const ValueKey('requester-name'),
                      controller: _nameController,
                      textCapitalization: TextCapitalization.words,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'Full name',
                        prefixIcon: Icon(Icons.person_outline_rounded),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().length < 2) {
                          return 'Enter your name.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      key: const ValueKey('requester-email'),
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'Email',
                        prefixIcon: Icon(Icons.email_outlined),
                      ),
                      validator: (value) {
                        final email = value?.trim() ?? '';
                        if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                            .hasMatch(email)) {
                          return 'Enter a valid email address.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      key: const ValueKey('requester-phone'),
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'Phone number',
                        prefixIcon: Icon(Icons.phone_outlined),
                      ),
                      validator: (value) {
                        final phone = value?.trim() ?? '';
                        final digits = phone.replaceAll(RegExp(r'\D'), '');
                        if (!RegExp(r'^[+0-9\s()-]+$').hasMatch(phone) ||
                            digits.length < 7 ||
                            digits.length > 15) {
                          return 'Enter a valid phone number.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      key: const ValueKey('requester-city'),
                      controller: _cityController,
                      textCapitalization: TextCapitalization.words,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'City',
                        prefixIcon: Icon(Icons.location_on_outlined),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().length < 2) {
                          return 'Enter your city.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      key: const ValueKey('requester-message'),
                      controller: _messageController,
                      textCapitalization: TextCapitalization.sentences,
                      minLines: 2,
                      maxLines: 4,
                      decoration: const InputDecoration(
                        labelText: 'Message to the owner (optional)',
                        hintText: 'Add a note about pickup or your request.',
                        alignLabelWithHint: true,
                      ),
                    ),
                    const SizedBox(height: 22),
                    FilledButton.icon(
                      key: const ValueKey('submit-marketplace-request'),
                      onPressed: _submit,
                      icon: const Icon(Icons.send_rounded),
                      label: Text(
                        _isExchange
                            ? 'Send exchange request'
                            : 'Send donation request',
                      ),
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(54),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Your details stay on this device in this demo.',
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
        ),
      ),
    );
  }

  Widget _productSummary(BuildContext context, MarketplaceListing listing) {
    final theme = Theme.of(context);
    final icon = switch (listing.category) {
      ListingCategory.uniform => Icons.checkroom_rounded,
      ListingCategory.textbook => Icons.menu_book_rounded,
      ListingCategory.supplies => Icons.backpack_rounded,
    };

    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      color: theme.colorScheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: theme.colorScheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              radius: 25,
              backgroundColor: Color(listing.coverColorValue)
                  .withValues(alpha: 0.16),
              child: Icon(icon, color: Color(listing.coverColorValue)),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Requesting',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    listing.title,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    '${listing.condition} · ${listing.city} · ${listing.seller}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 7),
                  Text(
                    listing.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionHeading(BuildContext context, String title) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleMedium
          ?.copyWith(fontWeight: FontWeight.w800),
    );
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final request = MarketplaceRequest(
      id: 'request-${DateTime.now().microsecondsSinceEpoch}',
      listing: widget.listing,
      requesterName: _nameController.text.trim(),
      requesterEmail: _emailController.text.trim(),
      requesterPhone: _phoneController.text.trim(),
      requesterCity: _cityController.text.trim(),
      message: _messageController.text.trim(),
      createdAt: DateTime.now(),
      offeredItemTitle: _isExchange
          ? _offeredTitleController.text.trim()
          : null,
      offeredItemDetails: _isExchange
          ? _offeredDetailsController.text.trim()
          : null,
    );
    widget.onSubmit(request);
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => RequestConfirmationPage(
          request: request,
          onViewRequests: widget.onViewRequests,
          onContinueBrowsing: widget.onContinueBrowsing,
        ),
      ),
    );
  }
}

class RequestConfirmationPage extends StatelessWidget {
  const RequestConfirmationPage({
    required this.request,
    required this.onViewRequests,
    required this.onContinueBrowsing,
    super.key,
  });

  final MarketplaceRequest request;
  final VoidCallback onViewRequests;
  final VoidCallback onContinueBrowsing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isExchange = request.listing.offer == ListingOffer.exchange;
    final requestType = isExchange ? 'exchange' : 'donation';

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Column(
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
                      Icons.check_rounded,
                      size: 52,
                      color: theme.colorScheme.onSecondaryContainer,
                    ),
                  ),
                  const SizedBox(height: 22),
                  Text(
                    isExchange
                        ? 'Exchange request sent!'
                        : 'Donation request sent!',
                    key: const ValueKey('request-confirmation-title'),
                    textAlign: TextAlign.center,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Your $requestType request for ${request.listing.title} is saved on this device.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 22),
                  Card(
                    margin: EdgeInsets.zero,
                    color: theme.colorScheme.surfaceContainerLow,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            request.listing.title,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text('Requester: ${request.requesterName}'),
                          Text('Contact: ${request.requesterEmail}'),
                          Text('Phone: ${request.requesterPhone}'),
                          Text('City: ${request.requesterCity}'),
                          if (request.offeredItemTitle != null) ...[
                            const SizedBox(height: 8),
                            Text(
                              'Offering: ${request.offeredItemTitle}',
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      key: const ValueKey('view-my-requests'),
                      onPressed: () {
                        Navigator.of(context)
                            .popUntil((route) => route.isFirst);
                        onViewRequests();
                      },
                      icon: const Icon(Icons.inbox_outlined),
                      label: const Text('View my requests'),
                    ),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: TextButton(
                      key: const ValueKey('continue-browsing-after-request'),
                      onPressed: () {
                        Navigator.of(context)
                            .popUntil((route) => route.isFirst);
                        onContinueBrowsing();
                      },
                      child: const Text('Continue browsing'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
