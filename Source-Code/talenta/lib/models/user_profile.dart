import 'package:cloud_firestore/cloud_firestore.dart';

class UserProfile {
  const UserProfile({
    required this.uid,
    required this.name,
    required this.email,
    required this.createdAt,
    this.bio = '',
    this.photoUrl = '',
    this.skillsOffered = const <String>[],
    this.skillsLearning = const <String>[],
  });

  final String uid;
  final String name;
  final String email;
  final DateTime createdAt;
  final String bio;
  final String photoUrl;
  final List<String> skillsOffered;
  final List<String> skillsLearning;

  UserProfile copyWith({
    String? uid,
    String? name,
    String? email,
    DateTime? createdAt,
    String? bio,
    String? photoUrl,
    List<String>? skillsOffered,
    List<String>? skillsLearning,
  }) {
    return UserProfile(
      uid: uid ?? this.uid,
      name: name ?? this.name,
      email: email ?? this.email,
      createdAt: createdAt ?? this.createdAt,
      bio: bio ?? this.bio,
      photoUrl: photoUrl ?? this.photoUrl,
      skillsOffered: skillsOffered ?? this.skillsOffered,
      skillsLearning: skillsLearning ?? this.skillsLearning,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'uid': uid,
      'name': name,
      'email': email,
      'bio': bio,
      'photoUrl': photoUrl,
      'skillsOffered': skillsOffered,
      'skillsLearning': skillsLearning,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  factory UserProfile.fromMap(Map<String, dynamic> map) {
    final dynamic rawCreatedAt = map['createdAt'];
    final DateTime parsedCreatedAt = rawCreatedAt is Timestamp
        ? rawCreatedAt.toDate()
        : DateTime.now();

    return UserProfile(
      uid: (map['uid'] as String?) ?? '',
      name: (map['name'] as String?) ?? '',
      email: (map['email'] as String?) ?? '',
      createdAt: parsedCreatedAt,
      bio: (map['bio'] as String?) ?? '',
      photoUrl: (map['photoUrl'] as String?) ?? '',
      skillsOffered: (map['skillsOffered'] as List<dynamic>? ?? const [])
          .whereType<String>()
          .toList(),
      skillsLearning: (map['skillsLearning'] as List<dynamic>? ?? const [])
          .whereType<String>()
          .toList(),
    );
  }
}
