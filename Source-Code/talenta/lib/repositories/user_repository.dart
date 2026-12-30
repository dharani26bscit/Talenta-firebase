import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/user_profile.dart';
import '../services/firestore_collections.dart';

class UserRepository {
  UserRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _users =>
      _firestore.collection(FirestoreCollections.users);

  Future<void> saveUserProfile(UserProfile profile) async {
    await _users.doc(profile.uid).set(
          profile.toMap(),
          SetOptions(merge: true),
        );
  }

  Future<UserProfile?> getUserProfile(String uid) async {
    final DocumentSnapshot<Map<String, dynamic>> doc =
        await _users.doc(uid).get();
    final Map<String, dynamic>? data = doc.data();
    if (!doc.exists || data == null) return null;
    return UserProfile.fromMap(data);
  }

  Stream<UserProfile?> watchUserProfile(String uid) {
    return _users.doc(uid).snapshots().map((doc) {
      final Map<String, dynamic>? data = doc.data();
      if (!doc.exists || data == null) return null;
      return UserProfile.fromMap(data);
    });
  }
}
