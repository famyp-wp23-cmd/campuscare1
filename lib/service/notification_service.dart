
import 'package:cloud_firestore/cloud_firestore.dart';

class NotificationService {
  static final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;

  static final CollectionReference<Map<String, dynamic>>
  _notifications = _firestore.collection('notifications');

  // Create a notification
  static Future<void> createNotification({
    required String recipientRole,
    required String recipientEmail,
    required String title,
    required String body,
    required String reportId,
    required String reportTitle,
    required String type,
  }) async {
    await _notifications.add({
      'recipientRole': recipientRole,
      'recipientEmail': recipientEmail.toLowerCase().trim(),
      'title': title,
      'body': body,
      'reportId': reportId,
      'reportTitle': reportTitle,
      'type': type,
      'isRead': false,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  // Get notifications for the current account
  static Stream<QuerySnapshot<Map<String, dynamic>>>
  getNotifications({
    required String recipientRole,
    required String recipientEmail,
  }) {
    return _notifications
        .where('recipientRole', isEqualTo: recipientRole)
        .where(
      'recipientEmail',
      isEqualTo: recipientEmail.toLowerCase().trim(),
    )
        .snapshots();
  }

  // Mark notification as read
  static Future<void> markAsRead(String notificationId) async {
    await _notifications.doc(notificationId).update({
      'isRead': true,
    });
  }
}
