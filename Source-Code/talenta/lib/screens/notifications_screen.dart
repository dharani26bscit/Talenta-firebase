import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';

import '../models/app_notification.dart';
import '../providers/auth_provider.dart';
import '../repositories/notification_repository.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({
    super.key,
    this.notificationsStream,
    this.onMarkAsRead,
    this.currentUid,
  });

  final Stream<List<AppNotification>>? notificationsStream;
  final Future<void> Function(String notificationId)? onMarkAsRead;
  final String? currentUid;

  Stream<List<AppNotification>> _resolveStream(BuildContext context) {
    if (notificationsStream != null) return notificationsStream!;
    final String uid =
        currentUid ?? AuthScope.maybeOf(context)?.user?.uid ?? '';
    if (Firebase.apps.isEmpty || uid.isEmpty) {
      return Stream.value(const <AppNotification>[]);
    }
    return NotificationRepository().watchUserNotifications(uid);
  }

  Future<void> _markRead(AppNotification notification) async {
    if (notification.isRead) return;
    if (onMarkAsRead != null) {
      await onMarkAsRead!(notification.id);
    } else if (Firebase.apps.isNotEmpty) {
      await NotificationRepository().markAsRead(notification.id);
    }
  }

  IconData _iconForType(String type) {
    switch (type.toLowerCase()) {
      case 'request':
        return Icons.school_outlined;
      case 'acceptance':
        return Icons.check_circle_outline;
      case 'rejection':
        return Icons.cancel_outlined;
      case 'completed':
        return Icons.task_alt_rounded;
      default:
        return Icons.notifications_outlined;
    }
  }

  Color _colorForType(String type, ColorScheme colorScheme) {
    switch (type.toLowerCase()) {
      case 'acceptance':
      case 'completed':
        return colorScheme.primary;
      case 'rejection':
        return colorScheme.error;
      default:
        return colorScheme.secondary;
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
      ),
      body: StreamBuilder<List<AppNotification>>(
        stream: _resolveStream(context),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting &&
              !snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  'Unable to load notifications.',
                  style: theme.textTheme.bodyMedium,
                ),
              ),
            );
          }

          final List<AppNotification> items =
              snapshot.data ?? const <AppNotification>[];
          if (items.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.notifications_none_rounded,
                          size: 36,
                          color: colorScheme.primary,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'No notifications yet.',
                          style: theme.textTheme.titleMedium,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Updates for learning requests, acceptances, rejections, and completed exchanges will appear here.',
                          style: theme.textTheme.bodyMedium,
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(20),
            itemCount: items.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final AppNotification notif = items[index];
              final Color accent = _colorForType(notif.type, colorScheme);
              return Card(
                color: notif.isRead
                    ? colorScheme.surfaceContainerLow
                    : colorScheme.primaryContainer.withValues(alpha: 0.28),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 10,
                  ),
                  leading: CircleAvatar(
                    backgroundColor: accent.withValues(alpha: 0.14),
                    foregroundColor: accent,
                    child: Icon(_iconForType(notif.type)),
                  ),
                  title: Text(notif.title),
                  subtitle: Text(notif.body),
                  trailing: notif.isRead
                      ? null
                      : Container(
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(
                            color: colorScheme.primary,
                            shape: BoxShape.circle,
                          ),
                        ),
                  onTap: () => _markRead(notif),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
