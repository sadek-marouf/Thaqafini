import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/BabyModel.dart';
import '../models/VaccineModel.dart';

class BabyRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> addBaby(BabyModel baby) async {
    await _firestore.collection('Babies').add(baby.toMap());
  }

  Future<BabyModel> getBabyById(String babyId) async {
    final doc = await _firestore.collection('Babies').doc(babyId).get();

    if (!doc.exists) {
      throw Exception("الطفل غير موجود");
    }

    return BabyModel.fromFirestore(doc.id, doc.data()!);
  }

  Stream<List<BabyModel>> getBabies(String parentId) {
    return _firestore
        .collection('Babies')
        .where('parentId', isEqualTo: parentId)
        .orderBy('birthDate', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
        .map((doc) => BabyModel.fromFirestore(doc.id, doc.data()))
        .toList());
  }

  Future<void> addGrowthRecord(String babyId, GrowthRecord record) async {
    await _firestore
        .collection('Babies')
        .doc(babyId)
        .collection('GrowthRecords')
        .add(record.toMap());
  }

  Stream<List<GrowthRecord>> getGrowthHistory(String babyId) {
    return _firestore
        .collection('Babies')
        .doc(babyId)
        .collection('GrowthRecords')
        .orderBy('date')
        .snapshots()
        .map((snapshot) => snapshot.docs
        .map((doc) => GrowthRecord.fromMap(doc.id, doc.data()))
        .toList());
  }
  Future<void> deleteVaccine(String babyId, String vaccineId) async {
    await _firestore
        .collection('Babies')
        .doc(babyId)
        .collection('Vaccines')
        .doc(vaccineId)
        .delete();
  }

  Future<String> addVaccine(String babyId, VaccineModel vaccine) async {
    final doc = await _firestore
        .collection('Babies')
        .doc(babyId)
        .collection('Vaccines')
        .add(vaccine.toMap());

    return doc.id;
  }

  Stream<List<VaccineModel>> getVaccines(String babyId) {
    return _firestore
        .collection('Babies')
        .doc(babyId)
        .collection('Vaccines')
        .orderBy('dateGiven', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
        .map((doc) => VaccineModel.fromMap(doc.id, doc.data()))
        .toList());
  }
}