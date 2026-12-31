import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

enum NotificationType { tripUpdate, groupInvite, message }

class AppNotification {
  final String id;
  final String title;
  final String body;
  final String timeLabel;
  final NotificationType type;
  final bool isRead;
  final String? inviteStatus; // 'accepted' | 'declined' | null

  const AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.timeLabel,
    required this.type,
    this.isRead = false,
    this.inviteStatus,
  });

  AppNotification copyWith({bool? isRead, String? inviteStatus}) =>
      AppNotification(
        id: id,
        title: title,
        body: body,
        timeLabel: timeLabel,
        type: type,
        isRead: isRead ?? this.isRead,
        inviteStatus: inviteStatus ?? this.inviteStatus,
      );
}

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final List<AppNotification> _items = [
    const AppNotification(
      id: 'n1',
      title: 'Group Invitation: West Coast Cruisers',
      body: 'Maya Lin invited you to join "San Francisco → Big Sur" (May 14–17).',
      timeLabel: '10m ago',
      type: NotificationType.groupInvite,
    ),
    const AppNotification(
      id: 'n2',
      title: 'New Message in National Park Explorers',
      body: 'Priya Nair: "Don’t forget to bring extra water for the Zion trail!"',
      timeLabel: '35m ago',
      type: NotificationType.message,
    ),
    const AppNotification(
      id: 'n3',
      title: 'Trip Update: Pacific Coast Highway',
      body: 'Stop "McWay Falls Overlook" was updated to 3:30 PM.',
      timeLabel: '2h ago',
      type: NotificationType.tripUpdate,
    ),
    const AppNotification(
      id: 'n4',
      title: 'Group Invitation: Austin Foodie Crew',
      body: 'Marcus Cole invited you to join the weekend BBQ road trip.',
      timeLabel: 'Yesterday',
      type: NotificationType.groupInvite,
      isRead: true,
    ),
  ];

  void _markAllRead() {
    setState(() {
      for (var i = 0; i < _items.length; i++) {
        _items[i] = _items[i].copyWith(isRead: true);
      }
    });
  }

  IconData _iconFor(NotificationType type) {
    switch (type) {
      case NotificationType.tripUpdate:
        return Icons.route_rounded;
      case NotificationType.groupInvite:
        return Icons.group_add_rounded;
      case NotificationType.message:
        return Icons.chat_bubble_rounded;
    }
  }

  Color _colorFor(NotificationType type) {
    switch (type) {
      case NotificationType.tripUpdate:
        return AppTheme.primaryTeal;
      case NotificationType.groupInvite:
        return AppTheme.sunsetOrange;
      case NotificationType.message:
        return const Color(0xFF2A9D8F);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          TextButton(
            onPressed: _markAllRead,
            child: const Text('Mark all read'),
          ),
        ],
      ),
      body: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
        itemCount: _items.length,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          final item = _items[index];
          final color = _colorFor(item.type);
          return Card(
            color: item.isRead ? null : color.withValues(alpha: 0.05),
            child: InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: () {
                setState(() => _items[index] = item.copyWith(isRead: true));
              },
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CircleAvatar(
                          backgroundColor: color.withValues(alpha: 0.14),
                          child: Icon(_iconFor(item.type), color: color),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      item.title,
                                      style: TextStyle(
                                        fontWeight: item.isRead
                                            ? FontWeight.w600
                                            : FontWeight.w800,
                                        fontSize: 14.5,
                                      ),
                                    ),
                                  ),
                                  if (!item.isRead)
                                    Container(
                                      width: 8,
                                      height: 8,
                                      decoration: BoxDecoration(
                                        color: color,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                item.body,
                                style: const TextStyle(fontSize: 13.5),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                item.timeLabel,
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  color: Colors.black45,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    if (item.type == NotificationType.groupInvite) ...[
                      const SizedBox(height: 10),
                      if (item.inviteStatus == null)
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            TextButton(
                              onPressed: () {
                                setState(() {
                                  _items[index] = item.copyWith(
                                    isRead: true,
                                    inviteStatus: 'declined',
                                  );
                                });
                              },
                              child: const Text('Decline'),
                            ),
                            const SizedBox(width: 8),
                            FilledButton(
                              onPressed: () {
                                setState(() {
                                  _items[index] = item.copyWith(
                                    isRead: true,
                                    inviteStatus: 'accepted',
                                  );
                                });
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Group invitation accepted!'),
                                  ),
                                );
                              },
                              child: const Text('Accept'),
                            ),
                          ],
                        )
                      else
                        Align(
                          alignment: Alignment.centerRight,
                          child: Chip(
                            label: Text(
                              item.inviteStatus == 'accepted'
                                  ? 'Accepted'
                                  : 'Declined',
                            ),
                          ),
                        ),
                    ],
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
