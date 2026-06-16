import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import '../theme/app_theme.dart';
import '../services/haptic_service.dart';
import '../widgets/components/tap_feedback.dart';

class NotificationsScreen extends ConsumerStatefulWidget {
  const NotificationsScreen({super.key});

  @override
  ConsumerState<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends ConsumerState<NotificationsScreen> {
  final List<Map<String, dynamic>> _notifications = [
    {
      'id': '1',
      'title': 'New Like!',
      'body': 'Sarah K. liked your prompt "Hyper-realistic Cyberpunk Street".',
      'type': 'like',
      'time': '2m ago',
      'isRead': false,
    },
    {
      'id': '2',
      'title': 'System Update',
      'body': 'BePrompter v2.0 is here with 6 new themes! Check them out.',
      'type': 'system',
      'time': '1h ago',
      'isRead': false,
    },
    {
      'id': '3',
      'title': 'New Remix',
      'body': 'Arjun M. remixed your "GPT-4 Python Script" prompt.',
      'type': 'remix',
      'time': '5h ago',
      'isRead': true,
    },
    {
      'id': '4',
      'title': 'Trending Creator',
      'body': "You're in the top 10 creators this week! 🏆",
      'type': 'achievement',
      'time': '1d ago',
      'isRead': true,
    },
    {
      'id': '5',
      'title': 'New Save',
      'body': 'Someone saved your prompt for later.',
      'type': 'save',
      'time': '2d ago',
      'isRead': true,
    },
  ];

  void _markAllRead() {
    setState(() {
      for (var n in _notifications) {
        n['isRead'] = true;
      }
    });
    HapticService.success();
  }

  void _dismissNotification(int index) {
    setState(() {
      _notifications.removeAt(index);
    });
    HapticService.light();
  }

  @override
  Widget build(BuildContext context) {
    final theme = ref.watch(themeDataProvider);

    return Scaffold(
      backgroundColor: theme.background,
      appBar: AppBar(
        backgroundColor: theme.background,
        elevation: 0,
        centerTitle: false,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => context.pop(),
        ),
        title: Text(
          'Notifications',
          overflow: TextOverflow.ellipsis,
          style: GoogleFonts.syne(fontSize: 24, fontWeight: FontWeight.bold, color: theme.textPrimary),
        ),
        actions: [
          TextButton(
            onPressed: _markAllRead,
            child: Text('MARK ALL READ', style: TextStyle(color: theme.accent, fontSize: 11, fontWeight: FontWeight.bold)),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: _notifications.isEmpty 
          ? _buildEmptyState(theme)
          : ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 16),
              itemCount: _notifications.length,
              itemBuilder: (context, index) {
                final n = _notifications[index];
                return _NotificationTile(
                  key: ValueKey(n['id']),
                  notification: n,
                  onDismiss: () => _dismissNotification(index),
                );
              },
            ),
    );
  }

  Widget _buildEmptyState(AppThemeData theme) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.notifications_none_rounded, size: 64, color: theme.textSecondary.withOpacity(0.1)),
          const SizedBox(height: 16),
          Text('All caught up!', style: GoogleFonts.inter(color: theme.textSecondary, fontWeight: FontWeight.bold)),
          Text('No new notifications for you.', style: GoogleFonts.inter(color: theme.textSecondary.withOpacity(0.5), fontSize: 12)),
        ],
      ),
    );
  }
}

class _NotificationTile extends ConsumerWidget {
  final Map<String, dynamic> notification;
  final VoidCallback onDismiss;

  const _NotificationTile({required super.key, required this.notification, required this.onDismiss});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeDataProvider);
    final isRead = notification['isRead'] as bool;

    return Dismissible(
      key: ValueKey(notification['id']),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        color: Colors.redAccent.withOpacity(0.1),
        child: const Icon(Icons.delete_sweep_rounded, color: Colors.redAccent),
      ),
      onDismissed: (_) => onDismiss(),
      child: TapFeedback(
        onTap: () {},
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          decoration: BoxDecoration(
            color: isRead ? Colors.transparent : theme.accent.withOpacity(0.03),
            border: Border(bottom: BorderSide(color: theme.border, width: 0.5)),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildTypeIcon(notification['type'], theme),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(notification['title'], style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.bold, color: theme.textPrimary)),
                        Text(notification['time'], style: TextStyle(fontSize: 10, color: theme.textSecondary.withOpacity(0.5))),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      notification['body'],
                      style: GoogleFonts.inter(fontSize: 13, color: isRead ? theme.textSecondary : theme.textPrimary.withOpacity(0.8), height: 1.4),
                    ),
                  ],
                ),
              ),
              if (!isRead)
                Container(
                  margin: const EdgeInsets.only(left: 12, top: 2),
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(color: theme.accent, shape: BoxShape.circle),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTypeIcon(String type, AppThemeData theme) {
    IconData icon;
    Color color;

    switch (type) {
      case 'like':
        icon = Icons.favorite_rounded;
        color = theme.accentSecondary;
        break;
      case 'remix':
        icon = Icons.bolt_rounded;
        color = theme.accent;
        break;
      case 'achievement':
        icon = Icons.emoji_events_rounded;
        color = Colors.amber;
        break;
      case 'save':
        icon = Icons.bookmark_rounded;
        color = Colors.blue;
        break;
      default:
        icon = Icons.notifications_rounded;
        color = theme.textSecondary;
    }

    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
      child: Icon(icon, color: color, size: 20),
    );
  }
}
