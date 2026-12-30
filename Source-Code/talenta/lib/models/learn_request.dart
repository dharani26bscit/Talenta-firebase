import 'package:cloud_firestore/cloud_firestore.dart';

enum RequestStatus {
  pending('Pending'),
  accepted('Accepted'),
  rejected('Rejected'),
  completed('Completed');

  const RequestStatus(this.label);
  final String label;

  static RequestStatus fromString(String value) {
    switch (value.trim().toLowerCase()) {
      case 'accepted':
      case 'approved':
        return RequestStatus.accepted;
      case 'rejected':
      case 'declined':
        return RequestStatus.rejected;
      case 'completed':
        return RequestStatus.completed;
      case 'pending':
      default:
        return RequestStatus.pending;
    }
  }
}

class LearnRequest {
  const LearnRequest({
    required this.id,
    required this.skillId,
    required this.skillTitle,
    required this.mentorName,
    this.mentorId = '',
    required this.category,
    required this.learnerUid,
    required this.learnerName,
    this.note = '',
    this.preferredMethod = 'Video Call',
    this.status = 'Pending',
    this.createdAt,
  });

  final String id;
  final String skillId;
  final String skillTitle;
  final String mentorName;
  final String mentorId;
  final String category;
  final String learnerUid;
  final String learnerName;
  final String note;
  final String preferredMethod;
  final String status;
  final DateTime? createdAt;

  RequestStatus get statusEnum => RequestStatus.fromString(status);

  bool isMentor({required String uid, required String userName}) {
    if (uid.isNotEmpty && mentorId == uid) return true;
    if (userName.trim().isNotEmpty &&
        mentorName.toLowerCase() == userName.trim().toLowerCase()) {
      return true;
    }
    return false;
  }

  bool isLearner(String uid) => uid.isNotEmpty && learnerUid == uid;

  bool canAcceptOrReject({required String uid, required String userName}) {
    return statusEnum == RequestStatus.pending &&
        isMentor(uid: uid, userName: userName);
  }

  bool canMarkCompleted({required String uid, required String userName}) {
    return statusEnum == RequestStatus.accepted &&
        (isMentor(uid: uid, userName: userName) || isLearner(uid));
  }

  bool canTransitionTo(RequestStatus next) {
    switch (statusEnum) {
      case RequestStatus.pending:
        return next == RequestStatus.accepted || next == RequestStatus.rejected;
      case RequestStatus.accepted:
        return next == RequestStatus.completed;
      case RequestStatus.rejected:
      case RequestStatus.completed:
        return false;
    }
  }

  bool isAuthorizedForTransition({
    required RequestStatus next,
    required String actorUid,
    required String actorName,
  }) {
    if (!canTransitionTo(next)) return false;
    switch (next) {
      case RequestStatus.accepted:
      case RequestStatus.rejected:
        return canAcceptOrReject(uid: actorUid, userName: actorName);
      case RequestStatus.completed:
        return canMarkCompleted(uid: actorUid, userName: actorName);
      case RequestStatus.pending:
        return false;
    }
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'skillId': skillId,
      'skillTitle': skillTitle,
      'mentorName': mentorName,
      'mentorId': mentorId,
      'category': category,
      'learnerUid': learnerUid,
      'learnerName': learnerName,
      'note': note,
      'preferredMethod': preferredMethod,
      'status': status,
      'createdAt': createdAt != null
          ? Timestamp.fromDate(createdAt!)
          : FieldValue.serverTimestamp(),
    };
  }

  factory LearnRequest.fromMap(String id, Map<String, dynamic> map) {
    final dynamic rawCreatedAt = map['createdAt'];
    final DateTime? parsedCreatedAt =
        rawCreatedAt is Timestamp ? rawCreatedAt.toDate() : null;

    return LearnRequest(
      id: id,
      skillId: (map['skillId'] as String?) ?? '',
      skillTitle: (map['skillTitle'] as String?) ?? 'Skill Request',
      mentorName: (map['mentorName'] as String?) ?? 'Talenta Mentor',
      mentorId: (map['mentorId'] as String?) ?? '',
      category: (map['category'] as String?) ?? 'Technology',
      learnerUid: (map['learnerUid'] as String?) ?? '',
      learnerName: (map['learnerName'] as String?) ?? 'Talenta Learner',
      note: (map['note'] as String?) ?? '',
      preferredMethod: (map['preferredMethod'] as String?) ?? 'Video Call',
      status: (map['status'] as String?) ?? 'Pending',
      createdAt: parsedCreatedAt,
    );
  }
}
