import 'package:cloud_firestore/cloud_firestore.dart';

class FavoriteItem {
  const FavoriteItem({
    required this.id,
    required this.userId,
    required this.skillId,
    required this.skillTitle,
    required this.mentorName,
    required this.category,
    required this.rating,
    required this.createdAt,
  });

  final String id;
  final String userId;
  final String skillId;
  final String skillTitle;
  final String mentorName;
  final String category;
  final double rating;
  final DateTime createdAt;

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'userId': userId,
      'skillId': skillId,
      'skillTitle': skillTitle,
      'mentorName': mentorName,
      'category': category,
      'rating': rating,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  factory FavoriteItem.fromMap(String id, Map<String, dynamic> map) {
    final dynamic rawCreatedAt = map['createdAt'];
    final DateTime parsedCreatedAt =
        rawCreatedAt is Timestamp ? rawCreatedAt.toDate() : DateTime.now();

    return FavoriteItem(
      id: id,
      userId: (map['userId'] as String?) ?? '',
      skillId: (map['skillId'] as String?) ?? '',
      skillTitle: (map['skillTitle'] as String?) ?? '',
      mentorName: (map['mentorName'] as String?) ?? '',
      category: (map['category'] as String?) ?? 'Technology',
      rating: (map['rating'] as num?)?.toDouble() ?? 4.8,
      createdAt: parsedCreatedAt,
    );
  }
}
