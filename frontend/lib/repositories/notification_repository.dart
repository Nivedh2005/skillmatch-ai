import '../core/network/api_client.dart';

class AppNotification {
  final int id;
  final String title;
  final String? body;
  final String type;
  final bool isRead;
  final String createdAt;

  AppNotification({
    required this.id,
    required this.title,
    this.body,
    required this.type,
    required this.isRead,
    required this.createdAt,
  });

  factory AppNotification.fromJson(Map<String, dynamic> json) => AppNotification(
        id: json['id'],
        title: json['title'] ?? '',
        body: json['body'],
        type: json['type'] ?? 'general',
        isRead: json['is_read'] ?? false,
        createdAt: json['created_at'] ?? '',
      );
}

class NotificationRepository {
  Future<List<AppNotification>> list() async {
    final res = await ApiClient.instance.get('/notifications');
    return (res['data']['notifications'] as List)
        .map((e) => AppNotification.fromJson(e))
        .toList();
  }

  Future<void> markRead(int id) => ApiClient.instance.put('/notifications/$id/read');
}
