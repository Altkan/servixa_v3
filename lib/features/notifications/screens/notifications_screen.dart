import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/providers/job_provider.dart';
import 'package:intl/intl.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final jobProvider = context.watch<JobProvider>();
    final notifications = jobProvider.notifications;

    return Scaffold(
      // --- ENDÜSTRİYEL AYDINLIK: FERAH ZEMİN --- ✅
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          "SİSTEM BİLDİRİMLERİ",
          style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w900,
              letterSpacing: 4,
              color: Colors.black),
        ),
        iconTheme: const IconThemeData(color: Colors.black),
        actions: [
          if (notifications.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(right: 8.0),
              child: TextButton(
                onPressed: () => jobProvider.markAllAsRead(),
                child: const Text(
                  "OKUNDU YAP",
                  style: TextStyle(
                      color: Colors.black,
                      fontSize: 10,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1),
                ),
              ),
            ),
        ],
      ),
      body: Column(
        children: [
          const SizedBox(height: 16),
          Expanded(
            child: Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(32),
                    topRight: Radius.circular(32)),
                boxShadow: [
                  BoxShadow(
                      color: Colors.black12,
                      blurRadius: 20,
                      offset: Offset(0, -5))
                ],
              ),
              child: notifications.isEmpty
                  ? _buildLightEmptyState()
                  : ListView.builder(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(24, 40, 24, 100),
                      itemCount: notifications.length,
                      itemBuilder: (context, index) {
                        return _buildLightNotificationItem(
                            context, jobProvider, notifications[index]);
                      },
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLightNotificationItem(
      BuildContext context, JobProvider provider, NotificationModel item) {
    final Color statusColor = _getIconColor(item.type);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: item.isRead ? Colors.white : const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: item.isRead ? const Color(0xFFF1F5F9) : Colors.black,
          width: 1.5,
        ),
      ),
      child: InkWell(
        onTap: () => provider.markAsRead(item.id),
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration:
                    const BoxDecoration(color: Colors.black, shape: BoxShape.circle),
                child: Icon(_getIcon(item.type), color: statusColor, size: 18),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            item.title.toUpperCase(),
                            style: TextStyle(
                              fontWeight: FontWeight.w900,
                              fontSize: 12,
                              letterSpacing: -0.2,
                              color: item.isRead
                                  ? const Color(0xFF94A3B8)
                                  : Colors.black,
                            ),
                          ),
                        ),
                        if (!item.isRead)
                          const CircleAvatar(
                              radius: 4, backgroundColor: Color(0xFFCCFF00)),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      item.message,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight:
                            item.isRead ? FontWeight.w500 : FontWeight.w700,
                        color: item.isRead
                            ? const Color(0xFFCBD5E1)
                            : const Color(0xFF334155),
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      DateFormat('HH:mm | dd.MM.yyyy').format(item.timestamp),
                      style: const TextStyle(
                          fontSize: 9,
                          color: Color(0xFF94A3B8),
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0.5),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLightEmptyState() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.sensors_off_rounded, size: 80, color: Color(0xFFF1F5F9)),
          SizedBox(height: 24),
          Text(
            "BİLDİRİM BULUNMUYOR",
            style: TextStyle(
                color: Color(0xFF94A3B8),
                fontWeight: FontWeight.w900,
                fontSize: 12,
                letterSpacing: 2),
          ),
          SizedBox(height: 8),
          Text(
            "Sistem şu an bekleme modunda.",
            style: TextStyle(
                color: Color(0xFFCBD5E1),
                fontSize: 11,
                fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }

  IconData _getIcon(NotificationType type) {
    switch (type) {
      case NotificationType.quote:
        return Icons.account_balance_wallet_rounded;
      case NotificationType.success:
        return Icons.verified_rounded;
      case NotificationType.warning:
        return Icons.gavel_rounded;
      case NotificationType.status:
        return Icons.analytics_rounded;
      default:
        return Icons.notifications_active_rounded;
    }
  }

  Color _getIconColor(NotificationType type) {
    switch (type) {
      case NotificationType.quote:
        return Colors.blueAccent;
      case NotificationType.success:
        return const Color(0xFFCCFF00);
      case NotificationType.warning:
        return Colors.redAccent;
      case NotificationType.status:
        return Colors.orangeAccent;
      default:
        return const Color(0xFF94A3B8);
    }
  }
}
