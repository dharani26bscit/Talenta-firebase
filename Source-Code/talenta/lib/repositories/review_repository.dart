import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/skill_review.dart';
import '../services/firestore_collections.dart';

class ReviewRepository {
  ReviewRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _reviews =>
      _firestore.collection(FirestoreCollections.reviews);

  Stream<List<SkillReview>> watchAllReviews() {
    return _reviews
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs
            .map((doc) => SkillReview.fromMap(doc.id, doc.data()))
            .toList());
  }

  Future<void> submitReview(SkillReview review) async {
    final String docId =
        review.requestId.isNotEmpty ? review.requestId : review.id;
    if (docId.isNotEmpty) {
      await _reviews.doc(docId).set(review.toMap(), SetOptions(merge: true));
    } else {
      await _reviews.add(review.toMap());
    }

    if (review.skillId.isNotEmpty) {
      final QuerySnapshot<Map<String, dynamic>> skillReviews =
          await _reviews.where('skillId', isEqualTo: review.skillId).get();
      if (skillReviews.docs.isNotEmpty) {
        double sum = 0;
        for (final doc in skillReviews.docs) {
          sum += (doc.data()['rating'] as num?)?.toDouble() ?? 5.0;
        }
        final double avg =
            double.parse((sum / skillReviews.docs.length).toStringAsFixed(1));
        await _firestore
            .collection(FirestoreCollections.skills)
            .doc(review.skillId)
            .update(<String, dynamic>{'rating': avg});
      }
    }
  }
}
