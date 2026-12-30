import 'package:cloud_firestore/cloud_firestore.dart';

class ChatThread {
  const ChatThread({
    required this.id,
    required this.participantIds,
    required this.participantNames,
    required this.lastMessage,
    required this.lastSenderId,
    required this.updatedAt,
    this.unreadCount = 0,
  });

  final String id;
  final List<String> participantIds;
  final Map<String, String> participantNames;
  final String lastMessage;
  final String lastSenderId;
  final DateTime updatedAt;
  final int unreadCount;

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'participantIds': participantIds,
      'participantNames': participantNames,
      'lastMessage': lastMessage,
      'lastSenderId': lastSenderId,
      'updatedAt': Timestamp.fromDate(updatedAt),
      'unreadCount': unreadCount,
    };
  }

  factory ChatThread.fromMap(String id, Map<String, dynamic> map) {
    final dynamic rawUpdated = map['updatedAt'];
    final DateTime parsedUpdated =
        rawUpdated is Timestamp ? rawUpdated.toDate() : DateTime.now();

    final List<String> ids = (map['participantIds'] as List<dynamic>? ?? [])
        .whereType<String>()
        .toList();

    final Map<String, String> names = <String, String>{};
    final dynamic rawNames = map['participantNames'];
    if (rawNames is Map) {
      rawNames.forEach((key, value) {
        if (key is String && value is String) {
          names[key] = value;
        }
      });
    }

    return ChatThread(
      id: id,
      participantIds: ids,
      participantNames: names,
      lastMessage: (map['lastMessage'] as String?) ?? '',
      lastSenderId: (map['lastSenderId'] as String?) ?? '',
      updatedAt: parsedUpdated,
      unreadCount: (map['unreadCount'] as num?)?.toInt() ?? 0,
    );
  }
}

class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.senderId,
    required this.senderName,
    required this.text,
    required this.sentAt,
    this.isRead = false,
  });

  final String id;
  final String senderId;
  final String senderName;
  final String text;
  final DateTime sentAt;
  final bool isRead;

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'senderId': senderId,
      'senderName': senderName,
      'text': text,
      'sentAt': Timestamp.fromDate(sentAt),
      'isRead': isRead,
    };
  }

  factory ChatMessage.fromMap(String id, Map<String, dynamic> map) {
    final dynamic rawSentAt = map['sentAt'];
    final DateTime parsedSentAt =
        rawSentAt is Timestamp ? rawSentAt.toDate() : DateTime.now();

    return ChatMessage(
      id: id,
      senderId: (map['senderId'] as String?) ?? '',
      senderName: (map['senderName'] as String?) ?? 'Talenta User',
      text: (map['text'] as String?) ?? '',
      sentAt: parsedSentAt,
      isRead: (map['isRead'] as bool?) ?? false,
    );
  }
}
