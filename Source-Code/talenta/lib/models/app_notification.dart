import 'package:cloud_firestore/cloud_firestore.dart';

class AppNotification {
  const AppNotification({
    required this.id,
    required this.userId,
    required this.title,
    required this.body,
    required this.type,
    this.referenceId = '',
    this.isRead = false,
    required this.createdAt,
  });

  final String id;
  final String userId;
  final String title;
  final String body;
  final String type; // e.g. 'request', 'chat', 'system'
  final String referenceId;
  final bool isRead;
  final DateTime createdAt;

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'userId': userId,
      'title': title,
      'body': body,
      'type': type,
      'referenceId': referenceId,
      'isRead': isRead,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  factory AppNotification.fromMap(String id, Map<String, dynamic> map) {
    final dynamic rawCreatedAt = map['createdAt'];
    final DateTime parsedCreatedAt =
        rawCreatedAt is Timestamp ? rawCreatedAt.toDate() : DateTime.now();

    return AppNotification(
      id: id,
      userId: (map['userId'] as String?) ?? '',
      title: (map['title'] as String?) ?? '',
      body: (map['body'] as String?) ?? '',
      type: (map['type'] as String?) ?? 'system',
      referenceId: (map['referenceId'] as String?) ?? '',
      isRead: (map['isRead'] as bool?) ?? false,
      createdAt: parsedCreatedAt,
    );
  }
}
