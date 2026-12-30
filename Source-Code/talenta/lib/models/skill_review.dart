import 'package:cloud_firestore/cloud_firestore.dart';

class SkillReview {
  const SkillReview({
    required this.id,
    required this.requestId,
    required this.skillId,
    required this.skillTitle,
    required this.mentorId,
    required this.mentorName,
    required this.learnerUid,
    required this.learnerName,
    required this.rating,
    required this.comment,
    required this.createdAt,
  });

  final String id;
  final String requestId;
  final String skillId;
  final String skillTitle;
  final String mentorId;
  final String mentorName;
  final String learnerUid;
  final String learnerName;
  final double rating;
  final String comment;
  final DateTime createdAt;

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'requestId': requestId,
      'skillId': skillId,
      'skillTitle': skillTitle,
      'mentorId': mentorId,
      'mentorName': mentorName,
      'learnerUid': learnerUid,
      'learnerName': learnerName,
      'rating': rating,
      'comment': comment,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  factory SkillReview.fromMap(String id, Map<String, dynamic> map) {
    final dynamic rawCreatedAt = map['createdAt'];
    final DateTime parsedCreatedAt =
        rawCreatedAt is Timestamp ? rawCreatedAt.toDate() : DateTime.now();
    final double parsedRating =
        (map['rating'] as num?)?.toDouble().clamp(1.0, 5.0) ?? 5.0;

    return SkillReview(
      id: id,
      requestId: (map['requestId'] as String?) ?? id,
      skillId: (map['skillId'] as String?) ?? '',
      skillTitle: (map['skillTitle'] as String?) ?? '',
      mentorId: (map['mentorId'] as String?) ?? '',
      mentorName: (map['mentorName'] as String?) ?? '',
      learnerUid: (map['learnerUid'] as String?) ?? '',
      learnerName: (map['learnerName'] as String?) ?? 'Talenta Learner',
      rating: parsedRating,
      comment: (map['comment'] as String?) ?? '',
      createdAt: parsedCreatedAt,
    );
  }
}
