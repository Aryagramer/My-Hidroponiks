import 'package:flutter/material.dart';

import '../models/hydro_data.dart';
import '../services/mqtt_service.dart';

class NotificationsSheet extends StatelessWidget {
  final MqttService mqtt;

  const NotificationsSheet({super.key, required this.mqtt});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: mqtt,
      builder: (context, _) {
        final items = mqtt.notifications;
        return Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.72,
          ),
          decoration: const BoxDecoration(
            color: Color(0xFFF3F7F4),
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(28),
              topRight: Radius.circular(28),
            ),
          ),
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 10),
                Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFFCBD5D0),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 14, 12, 10),
                  child: Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Notifikasi',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF1B2620),
                          ),
                        ),
                      ),
                      if (mqtt.unreadCount > 0)
                        TextButton(
                          onPressed: mqtt.markAllNotificationsRead,
                          child: const Text(
                            'Tandai dibaca',
                            style: TextStyle(
                              color: Color(0xFF11773C),
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      if (items.isNotEmpty)
                        IconButton(
                          tooltip: 'Hapus semua',
                          onPressed: mqtt.clearNotifications,
                          icon: const Icon(
                            Icons.delete_outline_rounded,
                            color: Color(0xFF607268),
                          ),
                        ),
                    ],
                  ),
                ),
                const Divider(height: 1, color: Color(0xFFE0E9E3)),
                if (items.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 48, horizontal: 24),
                    child: Column(
                      children: [
                        Icon(
                          Icons.notifications_none_rounded,
                          size: 48,
                          color: Color(0xFF9EB0A6),
                        ),
                        SizedBox(height: 10),
                        Text(
                          'Belum ada notifikasi',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF607268),
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  Flexible(
                    child: ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
                      shrinkWrap: true,
                      itemCount: items.length,
                      separatorBuilder: (context, index) =>
                          const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final item = items[index];
                        return _NotificationTile(item: item);
                      },
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _NotificationTile extends StatelessWidget {
  final AppNotification item;

  const _NotificationTile({required this.item});

  @override
  Widget build(BuildContext context) {
    final (IconData icon, Color color, Color bg) = switch (item.type) {
      NotificationType.warning => (
        Icons.warning_amber_rounded,
        const Color(0xFFD97706),
        const Color(0xFFFEF3C7),
      ),
      NotificationType.success => (
        Icons.check_circle_outline_rounded,
        const Color(0xFF158A44),
        const Color(0xFFDCFCE7),
      ),
      NotificationType.info => (
        Icons.info_outline_rounded,
        const Color(0xFF1A6D8A),
        const Color(0xFFE0F2FE),
      ),
    };

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: item.isRead
            ? null
            : Border.all(color: const Color(0xFF11773C).withAlpha(60)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A000000),
            blurRadius: 8,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 22),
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
                        style: const TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF1B2620),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      item.waktuFormatted,
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF607268),
                      ),
                    ),
                    if (!item.isRead) ...[
                      const SizedBox(width: 6),
                      Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: Color(0xFF11773C),
                          shape: BoxShape.circle,
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  item.message,
                  style: const TextStyle(
                    fontSize: 13,
                    height: 1.35,
                    color: Color(0xFF495A50),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
