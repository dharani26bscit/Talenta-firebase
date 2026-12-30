import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/skill_item.dart';
import '../services/firestore_collections.dart';

class SkillRepository {
  SkillRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _skills =>
      _firestore.collection(FirestoreCollections.skills);

  Stream<List<SkillItem>> watchSkills() {
    return _skills.snapshots().map((QuerySnapshot<Map<String, dynamic>> snap) {
      return snap.docs
          .map((QueryDocumentSnapshot<Map<String, dynamic>> doc) {
            return SkillItem.fromMap(doc.id, doc.data());
          })
          .toList();
    });
  }

  Future<void> addSkill(SkillItem skill) async {
    await _skills.add(skill.toMap());
  }
}
