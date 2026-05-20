import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/AdviceModel.dart';


class AdvicRepository {
  final _firestore = FirebaseFirestore.instance;
  final String collection = "MotivationalAdvice";
  Future<List<AdviceModel>> fetchAdvices() async {
    final snapshot = await _firestore.collection(collection).get();

    return snapshot.docs
        .map((doc) =>
        AdviceModel.fromMap(doc.data(), doc.id))
        .toList();
  }

  /// إضافة نصيحة
  Future<void> addAdvice(AdviceModel advice) async {
    await _firestore.collection(collection).add(advice.toMap());
  }

  /// تعديل نصيحة
  Future<void> updateAdvice(AdviceModel advice) async {
    await _firestore
        .collection(collection)
        .doc(advice.id)
        .update(advice.toMap());
  }

  /// حذف نصيحة
  Future<void> deleteAdvice(String id) async {
    await _firestore.collection(collection).doc(id).delete();
  }
}