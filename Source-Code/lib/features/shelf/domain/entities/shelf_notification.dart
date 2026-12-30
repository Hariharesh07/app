enum ShelfNotificationType { request, approval, rejection, message }

class ShelfNotification {
  const ShelfNotification({
    required this.id,
    required this.type,
    required this.title,
    required this.message,
    required this.receivedLabel,
    required this.isRead,
    this.isSample = false,
  });

  final String id;
  final ShelfNotificationType type;
  final String title;
  final String message;
  final String receivedLabel;
  final bool isRead;
  final bool isSample;

  ShelfNotification copyWith({bool? isRead}) {
    return ShelfNotification(
      id: id,
      type: type,
      title: title,
      message: message,
      receivedLabel: receivedLabel,
      isRead: isRead ?? this.isRead,
      isSample: isSample,
    );
  }
}
