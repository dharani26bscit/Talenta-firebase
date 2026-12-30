import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/learn_request.dart';
import '../services/firestore_collections.dart';
import 'chat_repository.dart';

class RequestRepository {
  RequestRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _requests =>
      _firestore.collection(FirestoreCollections.requests);

  Stream<List<LearnRequest>> watchRequests() {
    return _requests
        .snapshots()
        .map((QuerySnapshot<Map<String, dynamic>> snap) {
      return snap.docs
          .map((QueryDocumentSnapshot<Map<String, dynamic>> doc) {
            return LearnRequest.fromMap(doc.id, doc.data());
          })
          .toList();
    });
  }

  Future<void> createRequest(LearnRequest request) async {
    await _requests.add(request.toMap());
  }

  Future<void> updateRequestStatus({
    required LearnRequest request,
    required RequestStatus nextStatus,
    required String actorUid,
    required String actorName,
  }) async {
    if (!request.isAuthorizedForTransition(
      next: nextStatus,
      actorUid: actorUid,
      actorName: actorName,
    )) {
      throw StateError(
        'Unauthorized or invalid status transition from ${request.status} to ${nextStatus.label}.',
      );
    }

    await _requests.doc(request.id).update(<String, dynamic>{
      'status': nextStatus.label,
      'updatedAt': FieldValue.serverTimestamp(),
    });

    if (nextStatus == RequestStatus.accepted) {
      await ChatRepository(firestore: _firestore)
          .ensureChatForAcceptedRequest(request);
    }
  }
}
