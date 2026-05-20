import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_models.dart';

class AdminRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  //  جلب الأطباء
  Future<List<UserRegistrationModel>> fetchDoctors() async {
    final snapshot = await _firestore.collection('Doctors').get();
    print("/////////////////////////Doctors docs count: ${snapshot.docs.length}");

    return snapshot.docs
        .map((doc) => UserRegistrationModel.fromMap(doc.data(), doc.id))
        .toList();
  }
  //  جلب الحوامل
  Future<List<UserRegistrationModel>> fetchPregnantWomen() async {
    final snapshot = await _firestore.collection('PregnantWomen').get();

    return snapshot.docs
        .map((doc) => UserRegistrationModel.fromMap(doc.data(), doc.id))
        .toList();
  }

  // 🔴 حذف حساب نهائياً
  Future<void> deleteUserAccount(String uid, String role) async {
    String collection = role == 'Doctor' ? 'Doctors' : 'PregnantWomen';

    await _firestore.collection(collection).doc(uid).delete();
  }

  // 🟡 تعطيل / تفعيل حساب
  Future<void> toggleUserStatus({
    required String uid,
    required String role,
    required bool isActive,
  }) async {
    String collection = role == 'Doctor' ? 'Doctors' : 'PregnantWomen';

    await _firestore.collection(collection).doc(uid).update({
      'isActive': isActive,
    });
  }

//   // 🔹 إحصائيات
//   Future<Map<String, int>> getUsersCount() async {
//     final doctors = await _firestore.collection('Doctors').get();
//     final pregnant = await _firestore.collection('PregnantWomen').get();
//
//     return {
//       'doctorsCount': doctors.docs.length,
//       'pregnantCount': pregnant.docs.length,
//     };
//   }
 }