import 'package:flutter/material.dart';
import 'guest_room_details_screen.dart';

class NotificationsScreen extends StatefulWidget {
  final List<Map<String, dynamic>> allRooms;

  const NotificationsScreen({super.key, required this.allRooms});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final List<Map<String, dynamic>> _notifications = [
    {
      'title': 'Room 202 is now free',
      'subtitle': 'Just became available · Just now',
      'roomCode': '202',
      'color': const Color(0xFFD1FAE5),
      'read': false,
    },
    {
      'title': 'Schedule updated',
      'subtitle': 'CS 201 moved to Room 205 · 15m ago',
      'roomCode': '205',
      'color': const Color(0xFFECEEFE),
      'read': false,
    },
    {
      'title': 'Reminder: class in 10 min',
      'subtitle': 'Data Structures · Room 201 · 30m ago',
      'roomCode': '201',
      'color': const Color(0xFFFEF3C7),
      'read': true,
    },
    {
      'title': 'Room 201 now occupied',
      'subtitle': 'CS 201 started · 1h ago',
      'roomCode': '201',
      'color': const Color(0xFFFEE2E2),
      'read': true,
    },
  ];

  void _markAllRead() {
    setState(() {
      for (final item in _notifications) {
        item['read'] = true;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20.0, 16.0, 20.0, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: const Icon(
                      Icons.arrow_back_ios_new_rounded,
                      size: 18,
                      color: Color(0xFF111827),
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Text(
                    'Notifications',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF111827),
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(
                      Icons.done_all_rounded,
                      color: Color(0xFF243EA8),
                      size: 20,
                    ),
                    tooltip: 'Mark all read',
                    onPressed: _markAllRead,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Expanded(
                child: ListView.separated(
                  itemCount: _notifications.length,
                  separatorBuilder: (_, __) => const Divider(
                    height: 1,
                    color: Color(0xFFF3F4F6),
                  ),
                  itemBuilder: (context, index) {
                    final item = _notifications[index];
                    return ListTile(
                      contentPadding: const EdgeInsets.symmetric(vertical: 8),
                      onTap: () {
                        setState(() => item['read'] = true);
                        final room = widget.allRooms.firstWhere(
                          (r) => r['code'] == item['roomCode'],
                          orElse: () => widget.allRooms.first,
                        );
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => GuestRoomDetailsScreen(room: room),
                          ),
                        );
                      },
                      leading: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: item['color'] as Color,
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      title: Text(
                        item['title'] as String,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: (item['read'] as bool)
                              ? FontWeight.w600
                              : FontWeight.bold,
                          color: const Color(0xFF111827),
                        ),
                      ),
                      subtitle: Padding(
                        padding: const EdgeInsets.only(top: 4.0),
                        child: Text(
                          item['subtitle'] as String,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Color(0xFF6B7280),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
