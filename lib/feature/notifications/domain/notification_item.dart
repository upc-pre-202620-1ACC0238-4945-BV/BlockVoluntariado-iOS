class NotificationItem {
  final int id;
  final int userId;
  final String title;
  final String message;
  final String type;
  final bool isRead;
  final String sentAt;

  const NotificationItem({
    required this.id,
    required this.userId,
    required this.title,
    required this.message,
    required this.type,
    required this.isRead,
    required this.sentAt,
  });

  NotificationItem copyWith({bool? isRead}) {
    return NotificationItem(
      id: id,
      userId: userId,
      title: title,
      message: message,
      type: type,
      isRead: isRead ?? this.isRead,
      sentAt: sentAt,
    );
  }

  factory NotificationItem.fromJson(Map<String, dynamic> json) {
    final rawSent = json['sentAt']?.toString() ?? '';
    return NotificationItem(
      id: (json['id'] as num?)?.toInt() ?? 0,
      userId: (json['userId'] as num?)?.toInt() ?? 0,
      title: json['title']?.toString() ?? 'Notificación',
      message: json['message']?.toString() ?? '',
      type: json['type']?.toString() ?? 'SISTEMA',
      isRead: json['isRead'] as bool? ?? json['read'] as bool? ?? false,
      sentAt: rawSent.length >= 16 ? rawSent.substring(0, 16).replaceFirst('T', ' ') : rawSent,
    );
  }
}

class NotificationPreferencesItem {
  final int userId;
  final bool emailEnabled;
  final bool pushEnabled;
  final bool causeAlerts;

  const NotificationPreferencesItem({
    required this.userId,
    required this.emailEnabled,
    required this.pushEnabled,
    required this.causeAlerts,
  });

  factory NotificationPreferencesItem.fromJson(Map<String, dynamic> json) {
    return NotificationPreferencesItem(
      userId: (json['userId'] as num?)?.toInt() ?? 0,
      emailEnabled: json['emailEnabled'] as bool? ?? true,
      pushEnabled: json['pushEnabled'] as bool? ?? true,
      causeAlerts: json['causeAlerts'] as bool? ?? true,
    );
  }
}
