import 'package:flutter/material.dart';
import '../../core/network/api_client.dart';
import '../../core/theme/app_theme.dart';
import '../../repositories/notification_repository.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});
  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final _repo = NotificationRepository();
  List<AppNotification> _notifications = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final notifs = await _repo.list();
      setState(() => _notifications = notifs);
    } on ApiException catch (e) {
      setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _markRead(AppNotification n) async {
    if (n.isRead) return;
    try {
      await _repo.markRead(n.id);
      _load();
    } on ApiException catch (_) {
      // non-critical, ignore silently
    }
  }

  IconData _iconFor(String type) {
    switch (type) {
      case 'application':
        return Icons.assignment_turned_in_rounded;
      default:
        return Icons.notifications_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Notifications')),
      body: RefreshIndicator(
        onRefresh: _load,
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : _error != null
                ? Center(child: Text(_error!))
                : _notifications.isEmpty
                    ? ListView(children: const [
                        Padding(padding: EdgeInsets.all(32), child: Text('No notifications yet.', textAlign: TextAlign.center)),
                      ])
                    : ListView.separated(
                        itemCount: _notifications.length,
                        separatorBuilder: (_, __) => const Divider(height: 1),
                        itemBuilder: (context, i) {
                          final n = _notifications[i];
                          return ListTile(
                            onTap: () => _markRead(n),
                            leading: CircleAvatar(
                              backgroundColor: n.isRead
                                  ? Colors.grey.shade200
                                  : AppColors.primary.withOpacity(0.12),
                              child: Icon(_iconFor(n.type),
                                  color: n.isRead ? Colors.grey.shade500 : AppColors.primary, size: 20),
                            ),
                            title: Text(n.title,
                                style: TextStyle(fontWeight: n.isRead ? FontWeight.normal : FontWeight.w700)),
                            subtitle: n.body != null ? Text(n.body!) : null,
                            trailing: n.isRead ? null : const Icon(Icons.circle, size: 8, color: AppColors.primary),
                          );
                        },
                      ),
      ),
    );
  }
}
