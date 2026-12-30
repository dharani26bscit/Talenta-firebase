import 'package:cloud_firestore/cloud_firestore.dart';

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
