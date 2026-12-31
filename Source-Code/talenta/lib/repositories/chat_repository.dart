import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/chat_thread.dart';
import '../models/learn_request.dart';
import '../services/firestore_collections.dart';

class ChatRepository {
  ChatRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _chats =>
      _firestore.collection(FirestoreCollections.chats);

  static String buildDeterministicChatId({
    required String userA,
    required String userB,
    String skillId = '',
  }) {
    final List<String> pair = <String>[userA.trim(), userB.trim()]..sort();
    final String base = '${pair[0]}_${pair[1]}';
    return skillId.trim().isNotEmpty ? '${base}_${skillId.trim()}' : base;
  }

  Stream<List<ChatThread>> watchUserChats(String userId) {
    return _chats
        .where('participantIds', arrayContains: userId)
        .snapshots()
        .map((snap) {
      final List<ChatThread> list = snap.docs
          .map((doc) => ChatThread.fromMap(doc.id, doc.data()))
          .toList();
      list.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
      return list;
    });
  }

  Stream<List<ChatMessage>> watchMessages(String chatId) {
    return _chats
        .doc(chatId)
        .collection(FirestoreCollections.chatMessages)
        .orderBy('sentAt', descending: false)
        .snapshots()
        .map((snap) => snap.docs
            .map((doc) => ChatMessage.fromMap(doc.id, doc.data()))
            .toList());
  }

  Future<String> ensureChatForAcceptedRequest(LearnRequest request) async {
    final String mentorKey =
        request.mentorId.isNotEmpty ? request.mentorId : request.mentorName;
    final String learnerKey =
        request.learnerUid.isNotEmpty ? request.learnerUid : request.learnerName;

    final String chatId = buildDeterministicChatId(
      userA: mentorKey,
      userB: learnerKey,
      skillId: request.skillId,
    );

    final DocumentReference<Map<String, dynamic>> docRef = _chats.doc(chatId);
    final DocumentSnapshot<Map<String, dynamic>> existing = await docRef.get();
    if (existing.exists) {
      return chatId;
    }

    final List<String> participants = <String>[mentorKey, learnerKey]..sort();
    await docRef.set(
      ChatThread(
        id: chatId,
        participantIds: participants,
        participantNames: <String, String>{
          mentorKey: request.mentorName,
          learnerKey: request.learnerName,
        },
        lastMessage: 'Request accepted for ${request.skillTitle}',
        lastSenderId: mentorKey,
        updatedAt: DateTime.now(),
      ).toMap(),
    );
    return chatId;
  }

  Future<void> createOrUpdateThread(ChatThread thread) async {
    await _chats.doc(thread.id).set(thread.toMap(), SetOptions(merge: true));
  }

  Future<void> sendMessage({
    required String chatId,
    required ChatMessage message,
  }) async {
    final DocumentReference<Map<String, dynamic>> chatDoc = _chats.doc(chatId);
    await chatDoc
        .collection(FirestoreCollections.chatMessages)
        .add(message.toMap());
    await chatDoc.set(<String, dynamic>{
      'lastMessage': message.text,
      'lastSenderId': message.senderId,
      'updatedAt': Timestamp.fromDate(message.sentAt),
    }, SetOptions(merge: true));
  }
}
