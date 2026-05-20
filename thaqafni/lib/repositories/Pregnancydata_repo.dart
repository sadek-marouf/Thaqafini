import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/PregnancyLevelModel.dart';


class PregnancyRepository {
  final _firestore = FirebaseFirestore.instance;
  final String collection = "PregnancyInformation";

  /// جلب جميع الأسابيع
  Future<List<PregnancyLevelModel>> fetchLevels() async {
    final snapshot = await _firestore
        .collection(collection)
        .orderBy('week')
        .get();

    return snapshot.docs
        .map((doc) =>
        PregnancyLevelModel.fromMap(doc.data(), doc.id))
        .toList();
  }

  /// إضافة أسبوع جديد
  Future<void> addLevel(PregnancyLevelModel level) async {
    await _firestore.collection(collection).add(level.toMap());
  }

  /// تعديل أسبوع
  Future<void> updateLevel(String docId, PregnancyLevelModel level) async {
    await _firestore
        .collection(collection)
        .doc(docId)
        .update(level.toMap());
  }

  /// حذف أسبوع
  Future<void> deleteLevel(String docId) async {
    await _firestore.collection(collection).doc(docId).delete();
  }
}