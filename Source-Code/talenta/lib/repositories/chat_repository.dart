import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/chat_thread.dart';
import '../services/firestore_collections.dart';

class ChatRepository {
  ChatRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _chats =>
      _firestore.collection(FirestoreCollections.chats);

  Stream<List<ChatThread>> watchUserChats(String userId) {
    return _chats
        .where('participantIds', arrayContains: userId)
        .orderBy('updatedAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs
            .map((doc) => ChatThread.fromMap(doc.id, doc.data()))
            .toList());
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
