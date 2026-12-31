import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/favorite_item.dart';
import '../services/firestore_collections.dart';

class FavoriteRepository {
  FavoriteRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _favorites =>
      _firestore.collection(FirestoreCollections.favorites);

  Stream<List<FavoriteItem>> watchUserFavorites(String userId) {
    return _favorites
        .where('userId', isEqualTo: userId)
        .snapshots()
        .map((snap) {
      final List<FavoriteItem> list = snap.docs
          .map((doc) => FavoriteItem.fromMap(doc.id, doc.data()))
          .toList();
      list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return list;
    });
  }

  Future<void> addFavorite(FavoriteItem item) async {
    final String docId = '${item.userId}_${item.skillId}';
    await _favorites.doc(docId).set(item.toMap(), SetOptions(merge: true));
  }

  Future<void> removeFavorite({
    required String userId,
    required String skillId,
  }) async {
    final String docId = '${userId}_$skillId';
    await _favorites.doc(docId).delete();
  }
}
