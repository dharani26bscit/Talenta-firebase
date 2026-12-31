import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/app_notification.dart';
import '../models/learn_request.dart';
import '../services/firestore_collections.dart';
import 'chat_repository.dart';
import 'notification_repository.dart';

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
    final DocumentReference<Map<String, dynamic>> docRef =
        await _requests.add(request.toMap());

    if (request.mentorId.isNotEmpty) {
      await NotificationRepository(firestore: _firestore).createNotification(
        AppNotification(
          id: '',
          userId: request.mentorId,
          title: 'New Learning Request',
          body:
              '${request.learnerName} requested to learn ${request.skillTitle}.',
          type: 'request',
          referenceId: docRef.id,
          createdAt: DateTime.now(),
        ),
      );
    }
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

    final NotificationRepository notifRepo =
        NotificationRepository(firestore: _firestore);

    switch (nextStatus) {
      case RequestStatus.accepted:
        await ChatRepository(firestore: _firestore)
            .ensureChatForAcceptedRequest(request);
        if (request.learnerUid.isNotEmpty) {
          await notifRepo.createNotification(
            AppNotification(
              id: '',
              userId: request.learnerUid,
              title: 'Request Accepted',
              body:
                  '${request.mentorName} accepted your request for ${request.skillTitle}.',
              type: 'acceptance',
              referenceId: request.id,
              createdAt: DateTime.now(),
            ),
          );
        }
      case RequestStatus.rejected:
        if (request.learnerUid.isNotEmpty) {
          await notifRepo.createNotification(
            AppNotification(
              id: '',
              userId: request.learnerUid,
              title: 'Request Rejected',
              body:
                  '${request.mentorName} declined your request for ${request.skillTitle}.',
              type: 'rejection',
              referenceId: request.id,
              createdAt: DateTime.now(),
            ),
          );
        }
      case RequestStatus.completed:
        final String targetUid =
            actorUid == request.learnerUid ? request.mentorId : request.learnerUid;
        if (targetUid.isNotEmpty) {
          await notifRepo.createNotification(
            AppNotification(
              id: '',
              userId: targetUid,
              title: 'Exchange Completed',
              body:
                  'Skill exchange for ${request.skillTitle} has been marked completed.',
              type: 'completed',
              referenceId: request.id,
              createdAt: DateTime.now(),
            ),
          );
        }
      case RequestStatus.pending:
        break;
    }
  }
}
