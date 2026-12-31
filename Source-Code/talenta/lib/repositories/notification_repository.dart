import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/app_notification.dart';
import '../services/firestore_collections.dart';

class NotificationRepository {
  NotificationRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _notifications =>
      _firestore.collection(FirestoreCollections.notifications);

  Stream<List<AppNotification>> watchUserNotifications(String userId) {
    return _notifications
        .where('userId', isEqualTo: userId)
        .snapshots()
        .map((snap) {
      final List<AppNotification> list = snap.docs
          .map((doc) => AppNotification.fromMap(doc.id, doc.data()))
          .toList();
      list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return list;
    });
  }

  Future<void> createNotification(AppNotification notification) async {
    await _notifications.add(notification.toMap());
  }

  Future<void> markAsRead(String notificationId) async {
    await _notifications.doc(notificationId).update(<String, dynamic>{
      'isRead': true,
    });
  }
}
