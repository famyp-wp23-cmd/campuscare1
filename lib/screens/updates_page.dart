
import 'package:material_ui/material_ui.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../constants/app_colors.dart';
import '../models/campus_report.dart';
import '../models/portal.dart';
import '../utils/user_session.dart';
import '../service/notification_service.dart';
import '../widgets/common_widgets.dart';
import '../widgets/headers.dart';
import 'report_detail_page.dart';

class UpdatesPage extends StatelessWidget {
  const UpdatesPage({
    super.key,
    required this.portal,
  });

  final Portal portal;

  String get recipientRole => switch (portal) {
    Portal.student => 'student',
    Portal.administrator => 'administrator',
    Portal.staff => 'staff',
  };

  IconData _notificationIcon(String type) {
    return switch (type) {
      'submitted' => Icons.assignment_outlined,
      'assigned' => Icons.person_add_alt_1,
      'status_updated' => Icons.sync,
      _ => Icons.notifications_outlined,
    };
  }

  String _formatTime(dynamic timestamp) {
    if (timestamp == null || timestamp is! Timestamp) {
      return 'Just now';
    }

    final date = timestamp.toDate().toLocal();
    final now = DateTime.now();

    final time =
        '${date.hour.toString().padLeft(2, '0')}:'
        '${date.minute.toString().padLeft(2, '0')}';

    if (date.year == now.year &&
        date.month == now.month &&
        date.day == now.day) {
      return 'Today · $time';
    }

    return '${date.day.toString().padLeft(2, '0')} '
        '${_month(date.month)} · $time';
  }

  String _month(int month) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];

    return months[month - 1];
  }

  Future<void> _openNotification(
      BuildContext context,
      String notificationId,
      String reportId,
      ) async {
    try {
      await NotificationService.markAsRead(notificationId);

      final doc = await FirebaseFirestore.instance
          .collection('reports')
          .doc(reportId)
          .get();

      if (!context.mounted) return;

      if (!doc.exists) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('The maintenance report could not be found.'),
          ),
        );
        return;
      }

      final data = doc.data()!;

      final report = CampusReport(
        id: doc.id,
        title: data['title'] ?? '',
        category: data['category'] ?? '',
        building: data['building'] ?? '',
        location: data['location'] ?? '',
        description: data['description'] ?? '',
        reporter: data['reporter'] ?? '',
        reporterUid: data['reporterUid'] ?? '',
        reporterEmail: data['reporterEmail'] ?? '',
        date: data['date'] ?? '',
        status: data['status'] ?? 'Pending',
        assignee: data['assignee'] ?? '',
        adminRemarks: data['adminRemarks'] ?? '',
      );

      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ReportDetailPage(
            report: report,
            portal: portal,
          ),
        ),
      );
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Unable to open notification: $e'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final email = UserSession.getEmail(portal);

    return ScreenBody(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const BrandLine(),
          const PageHeading(
            title: 'Notifications',
            subtitle: 'Stay in the loop, from report to repair.',
          ),
          const SizedBox(height: 16),
          const Panel(
            child: Center(
              child: Text(
                'All Updates',
                style: TextStyle(
                  color: forest,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),

          StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: NotificationService.getNotifications(
              recipientRole: recipientRole,
              recipientEmail: email,
            ),
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return EmptyState(
                  text: 'Unable to load notifications: ${snapshot.error}',
                );
              }

              if (snapshot.connectionState ==
                  ConnectionState.waiting) {
                return const Center(
                  child: Padding(
                    padding: EdgeInsets.all(25),
                    child: CircularProgressIndicator(),
                  ),
                );
              }

              final notifications =
                  snapshot.data?.docs.toList() ?? [];

              notifications.sort((a, b) {
                final aTime = a.data()['createdAt'] as Timestamp?;
                final bTime = b.data()['createdAt'] as Timestamp?;

                if (aTime == null) return 1;
                if (bTime == null) return -1;

                return bTime.compareTo(aTime);
              });

              if (notifications.isEmpty) {
                return const EmptyState(
                  text: 'No notifications yet. Updates about your reports will appear here.',
                );
              }

              return Column(
                children: [
                  for (final notification in notifications)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: NotificationCard(
                        icon: _notificationIcon(
                          notification.data()['type'] ?? '',
                        ),
                        title: notification.data()['title'] ?? '',
                        body: notification.data()['body'] ?? '',
                        tag: '${notification.data()['reportId'] ?? ''}'
                            ' · ${notification.data()['reportTitle'] ?? ''}',
                        time: _formatTime(
                          notification.data()['createdAt'],
                        ),
                        isRead:
                        notification.data()['isRead'] ?? false,
                        onTap: () => _openNotification(
                          context,
                          notification.id,
                          notification.data()['reportId'] ?? '',
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
