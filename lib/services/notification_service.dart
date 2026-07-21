import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:hospital_ops_mobile/models/notification_model.dart';

class NotificationService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _notifications => _firestore.collection('notifications');

  Stream<List<AppNotificationModel>> streamNotifications() {
    return _notifications.orderBy('createdAt', descending: true).snapshots().map(
      (snapshot) => snapshot.docs.map((doc) => AppNotificationModel.fromMap({...doc.data(), 'notificationId': doc.id})).toList(),
    );
  }

  Future<void> createNotification(AppNotificationModel notification) async {
    await _notifications.doc(notification.notificationId).set(notification.toMap());
  }

  Future<void> markAsRead(String id) async {
    await _notifications.doc(id).update({'isRead': true});
  }

  Future<void> markAsUnread(String id) async {
    await _notifications.doc(id).update({'isRead': false});
  }
}
