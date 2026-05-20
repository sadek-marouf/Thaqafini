import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/DietaryPlanModel.dart';


class DietaryPlanRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String collectionName = 'DietaryPlans';

  /// جلب جميع الخطط
  Future<List<DietaryPlanModel>> fetchAllPlans() async {
    try {
      final snapshot = await _firestore.collection(collectionName).get();
      return snapshot.docs
          .map((doc) => DietaryPlanModel.fromMap(doc.data(), doc.id))
          .toList();
    } catch (e) {
      throw Exception('خطأ في جلب الخطط: $e');
    }
  }

  /// إضافة خطة جديدة
  Future<void> addPlan(DietaryPlanModel plan) async {
    try {
      await _firestore.collection(collectionName).add(plan.toMap());
    } catch (e) {
      throw Exception('فشل إضافة الخطة: $e');
    }
  }

  /// تعديل خطة موجودة
  Future<void> updatePlan(DietaryPlanModel plan) async {
    try {
      await _firestore.collection(collectionName).doc(plan.id).update(plan.toMap());
    } catch (e) {
      throw Exception('فشل تعديل الخطة: $e');
    }
  }

  /// حذف خطة
  Future<void> deletePlan(String id) async {
    try {
      await _firestore.collection(collectionName).doc(id).delete();
    } catch (e) {
      throw Exception('فشل حذف الخطة: $e');
    }
  }
}