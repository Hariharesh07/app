import 'package:material_ui/material_ui.dart';

import '../../domain/entities/shelf_notification.dart';

class NotificationCenterPage extends StatefulWidget {
  const NotificationCenterPage({
    required this.notifications,
    required this.onBack,
    required this.onMarkRead,
    required this.onMarkAllRead,
    super.key,
  });

  final List<ShelfNotification> notifications;
  final VoidCallback onBack;
  final ValueChanged<String> onMarkRead;
  final VoidCallback onMarkAllRead;

  @override
  State<NotificationCenterPage> createState() => _NotificationCenterPageState();
}

class _NotificationCenterPageState extends State<NotificationCenterPage> {
  ShelfNotificationType? _selectedType;
  bool _showUnreadOnly = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final unreadCount = widget.notifications
        .where((item) => !item.isRead)
        .length;
    final filtered = widget.notifications.where((item) {
      if (_selectedType != null && item.type != _selectedType) return false;
      if (_showUnreadOnly && item.isRead) return false;
      return true;
    }).toList();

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
                    key: const ValueKey('notification-center-back'),
                    tooltip: 'Back to listings',
                    onPressed: widget.onBack,
                    icon: const Icon(Icons.arrow_back_rounded),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Notifications',
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  if (unreadCount > 0)
                    TextButton(
                      key: const ValueKey('mark-all-notifications-read'),
                      onPressed: widget.onMarkAllRead,
                      child: const Text('Mark all read'),
                    ),
                ],
              ),
              const SizedBox(height: 4),
              Padding(
                padding: const EdgeInsets.only(left: 56),
                child: Text(
                  unreadCount == 0
                      ? 'You’re all caught up.'
                      : '$unreadCount unread ${unreadCount == 1 ? 'notification' : 'notifications'}',
                  key: const ValueKey('notification-unread-count'),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.only(left: 56),
                child: Text(
                  'Sample activity is stored locally until notifications are connected to an account.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  FilterChip(
                    key: const ValueKey('notification-filter-all'),
                    label: const Text('All'),
                    selected: !_showUnreadOnly && _selectedType == null,
                    onSelected: (_) => setState(() {
                      _selectedType = null;
                      _showUnreadOnly = false;
                    }),
                  ),
                  FilterChip(
                    key: const ValueKey('notification-filter-unread'),
                    label: const Text('Unread'),
                    selected: _showUnreadOnly,
                    onSelected: (_) => setState(() {
                      _showUnreadOnly = !_showUnreadOnly;
                    }),
                  ),
                  for (final type in ShelfNotificationType.values)
                    FilterChip(
                      key: ValueKey('notification-filter-${type.name}'),
                      label: Text(_typeLabel(type)),
                      selected: _selectedType == type,
                      onSelected: (_) => setState(() {
                        _selectedType = _selectedType == type ? null : type;
                      }),
                    ),
                ],
              ),
              const SizedBox(height: 18),
              if (filtered.isEmpty)
                _emptyState(context)
              else
                for (final notification in filtered) ...[
                  _notificationCard(context, notification),
                  const SizedBox(height: 10),
                ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _notificationCard(
    BuildContext context,
    ShelfNotification notification,
  ) {
    final theme = Theme.of(context);
    final color = _typeColor(theme, notification.type);

    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      color: notification.isRead
          ? theme.colorScheme.surface
          : theme.colorScheme.primaryContainer.withValues(alpha: 0.35),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: theme.colorScheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                CircleAvatar(
                  backgroundColor: color.withValues(alpha: 0.14),
                  child: Icon(_typeIcon(notification.type), color: color),
                ),
                if (!notification.isRead)
                  Positioned(
                    top: -1,
                    right: -1,
                    child: Container(
                      key: ValueKey('unread-indicator-${notification.id}'),
                      width: 11,
                      height: 11,
                      decoration: BoxDecoration(
                        color: theme.colorScheme.error,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: theme.colorScheme.surface,
                          width: 1.5,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 5,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        _typeLabel(notification.type),
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: color,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      if (notification.isSample)
                        Text(
                          'SAMPLE',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                            letterSpacing: 0.6,
                          ),
                        ),
                      Text(
                        notification.receivedLabel,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Text(
                    notification.title,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: notification.isRead
                          ? FontWeight.w600
                          : FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    notification.message,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                      height: 1.4,
                    ),
                  ),
                  if (!notification.isRead) ...[
                    const SizedBox(height: 8),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton.icon(
                        key: ValueKey(
                          'mark-notification-read-${notification.id}',
                        ),
                        onPressed: () => widget.onMarkRead(notification.id),
                        icon: const Icon(Icons.done_rounded, size: 18),
                        label: const Text('Mark as read'),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _emptyState(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 48),
      child: Column(
        children: [
          Icon(
            _showUnreadOnly
                ? Icons.mark_email_read_outlined
                : Icons.notifications_none_rounded,
            size: 44,
            color: theme.colorScheme.secondary,
          ),
          const SizedBox(height: 12),
          Text(
            _showUnreadOnly
                ? 'No unread notifications.'
                : 'No notifications in this category.',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  String _typeLabel(ShelfNotificationType type) => switch (type) {
    ShelfNotificationType.request => 'New request',
    ShelfNotificationType.approval => 'Approval',
    ShelfNotificationType.rejection => 'Rejection',
    ShelfNotificationType.message => 'Message',
  };

  IconData _typeIcon(ShelfNotificationType type) => switch (type) {
    ShelfNotificationType.request => Icons.inbox_outlined,
    ShelfNotificationType.approval => Icons.check_circle_outline_rounded,
    ShelfNotificationType.rejection => Icons.cancel_outlined,
    ShelfNotificationType.message => Icons.chat_bubble_outline_rounded,
  };

  Color _typeColor(ThemeData theme, ShelfNotificationType type) =>
      switch (type) {
        ShelfNotificationType.request => theme.colorScheme.primary,
        ShelfNotificationType.approval => Colors.green.shade700,
        ShelfNotificationType.rejection => theme.colorScheme.error,
        ShelfNotificationType.message => theme.colorScheme.tertiary,
      };
}
