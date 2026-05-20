import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class HealthRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final String _baseUrl = "https://adminthaqafinii-thqaqfiniai.hf.space";

  String? get currentUid => _auth.currentUser?.uid;

  Future<void> updateBasicHealthData({
    required double weight,
    required int numberOfChildren,

  }) async {
    if (currentUid == null) throw Exception("User not authenticated");
    await _firestore.collection('PregnantWomen').doc(currentUid).set({
      'weight': weight,
      'numberOfChildren': numberOfChildren,


    }, SetOptions(merge: true));
  }

  Future<String> getRandomMotivationalAdvice() async {
    try {
      final QuerySnapshot snapshot = await _firestore.collection('MotivationalAdvice').get();

      if (snapshot.docs.isNotEmpty) {

        final list = snapshot.docs;
        list.shuffle();


        return list.first.get('text') as String;
      } else {
        return "أنتِ أم رائعة، اعتني بنفسك!";
      }
    } catch (e) {
      print("Error fetching advice: $e");
      return "ابتسمي... فطفلك يشعر بمشاعرك";
    }
  }
  Future<Map<String, dynamic>?> getLastHealthRecord() async {
    if (currentUid == null) return null;

    final snapshot = await _firestore
        .collection('PregnantWomen')
        .doc(currentUid)
        .collection('HealthRecords')
        .where('type', isEqualTo: 'Maternal_Health')
        .orderBy('createdAt', descending: true)
        .limit(1)
        .get();

    if (snapshot.docs.isEmpty) return null;

    return snapshot.docs.first.data();
  }

  Future<Map<String, dynamic>> getMaternalPrediction({
    required int age, required int systolic,
    required int diastolic, required double bs,
    required double temp, required int heartRate,
  }) async {final url = Uri.parse('$_baseUrl/predict_maternal');
    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          "age": age,
          "systolic_bp": systolic,
          "diastolic_bp": diastolic,
          "bs": bs,
          "body_temp": temp,
          "heart_rate": heartRate,
        }),);
      if (response.statusCode == 200) {
        return jsonDecode(response.body);} else {
        return {"error": "Server Error (${response.statusCode})"};
      }
    } catch (e) {
      return {"error": "Connection Failed"};}}
  // =
  Future<Map<String, dynamic>> getGeneticPrediction({
    required int age, required int familyHistory,
    required double hemoglobin, required double fetalHemoglobin,
    required double sweatChloride, required double sickledRbcPercent,
  }) async {
    final url = Uri.parse('$_baseUrl/predict_genetic');
    try {
      final response = await http.post(url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          "age": age, "family_history": familyHistory, "hemoglobin": hemoglobin,
          "fetal_hemoglobin": fetalHemoglobin, "sweat_chloride": sweatChloride,
          "sickled_rbc_percent": sickledRbcPercent,
        }),
      );
      return response.statusCode == 200 ? jsonDecode(response.body) : {"error": "Error"};
    } catch (e) { return {"error": "Failed"}; }
  }

  Future<void> saveHealthRecord(Map<String, dynamic> recordData) async {
    if (currentUid == null) {
      throw Exception("User not authenticated");
    }

    await _firestore
        .collection('PregnantWomen')
        .doc(currentUid)
        .collection('HealthRecords')
        .add({
      ...recordData,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }



  Future<void> uploadAndSaveDocument(File file, String note) async {
    if (currentUid == null) {
      throw Exception("User not authenticated");
    }
    String cloudName = "dpbxilnfe";
    String uploadPreset = "maternal_health";

    try {

      final url = Uri.parse('https://api.cloudinary.com/v1_1/$cloudName/upload');

      final request = http.MultipartRequest('POST', url)
        ..fields['upload_preset'] = uploadPreset
        ..fields['folder'] = 'medical_docs'
        ..files.add(await http.MultipartFile.fromPath('file', file.path));
      final response = await request.send();
      final responseData = await response.stream.toBytes();
      final responseString = String.fromCharCodes(responseData);
      final jsonResponse = jsonDecode(responseString);

      if (response.statusCode == 200) {
        // 3. الحصول على رابط الصورة المباشر من Cloudinary
        String imageUrl = jsonResponse['secure_url'];
        await saveHealthRecord({
          'type': 'Medical_Document',
          'fileUrl': imageUrl,
          'note': note,
        });
      } else {throw Exception("فشل رفع الملف: ${jsonResponse['error']['message']}");}
    } catch (e) {
      throw Exception("حدث خطأ أثناء الاتصال بـ Cloudinary: $e");
    }
  }
}

