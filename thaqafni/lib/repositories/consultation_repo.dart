import 'dart:convert';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:googleapis_auth/auth_io.dart';
import '../models/ConsultationModel.dart';
import 'package:http/http.dart' as http;

class ConsultationRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String cloudName = "dpbxilnfe";
  final String uploadPreset = "consultation";
  Future<bool> isDoctorActive(String doctorId) async {
    final doc = await _firestore
        .collection('Doctors')
        .doc(doctorId)
        .get();

    if (!doc.exists) return false;

    final data = doc.data() as Map<String, dynamic>;
    return data['isActive'] ?? false;
  }



  Future<String?> getReceiverToken(String receiverId, bool isDoctor) async {
    try {

      String collection = isDoctor ? 'Doctors' : 'PregnantWomen';

      DocumentSnapshot doc = await FirebaseFirestore.instance
          .collection(collection)
          .doc(receiverId)
          .get();

      if (doc.exists && doc.data() != null) {
        Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
        return data['fcmToken'];
      }
      return null;
    } catch (e) {
      print("خطأ في جلب التوكن: $e");
      return null;
    }
  }

  Future<void> sendNotification(String receiverToken, String title, String body) async {
    final serviceAccountMap = {}
    try {
      final credentials = ServiceAccountCredentials.fromJson(serviceAccountMap);
      final scopes = ['https://www.googleapis.com/auth/firebase.messaging'];
      final client = await clientViaServiceAccount(credentials, scopes);
      final String url = 'https://fcm.googleapis.com/v1/projects/thaqafni-e020a/messages:send';
      final response = await http.post(
        Uri.parse(url),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer ${client.credentials.accessToken.data}',
        },
        body: jsonEncode({
          'message': {
            'token': receiverToken,
            'notification': {
              'title': title,
              'body': body,},}}),);

      if (response.statusCode == 200) {
        print("✅ تم الإرسال بنجاح!");
      } else {
        print("❌ فشل الإرسال: ${response.body}");
      }
      client.close();
    } catch (e) {
      print("⚠️ خطأ في الإرسال: $e");
    }
  }


  Future<String?> uploadToCloudinary(File file) async {
    try {
      final url = Uri.parse("https://api.cloudinary.com/v1_1/$cloudName/upload");
      var request = http.MultipartRequest("POST", url);
      request.fields['upload_preset'] = uploadPreset;
      var pic = await http.MultipartFile.fromPath('file', file.path);
      request.files.add(pic);
      var response = await request.send();
      var responseData = await response.stream.toBytes();
      var responseString = String.fromCharCodes(responseData);
      var jsonResponse = jsonDecode(responseString);

      if (response.statusCode == 200) {
        return jsonResponse['secure_url'];
      } else {
        print("خطأ من Cloudinary: ${jsonResponse['error']['message']}");
        return null;
      }
    } catch (e) {
      print("خطأ أثناء الاتصال بالخادم: $e");
      return null;
    }
  }

  Future<void> requestConsultation(ConsultationModel consultation, {String? imageUrl}) async {
    Map<String, dynamic> data = consultation.toFirestore();
    if (imageUrl != null) {
      data['messages'][0]['image_url'] = imageUrl;
    }


    await _firestore.collection('consultations').add(data);


    String? docToken = await getReceiverToken(consultation.dId, true);

    if (docToken != null) {
      await sendNotification(
          docToken,
          "استشارة جديدة من ${consultation.prName}",
          consultation.messages.first['text'] ?? "لديكِ رسالة جديدة"
      );
    }
  }

  Future<void> sendMessage(String conId, Map<String, dynamic> messageData, String receiverId) async {
    await _firestore.collection('consultations').doc(conId).update({
      'messages': FieldValue.arrayUnion([messageData]),
      'status': messageData['sender_role'] == 'doctor' ? 'answered' : 'pending',
      'last_update': FieldValue.serverTimestamp(),
    });
    bool isReceiverDoctor = messageData['sender_role'] == 'patient';
    String? token = await getReceiverToken(receiverId, isReceiverDoctor);
    if (token != null) {
      await sendNotification(
          token,
          messageData['sender_role'] == 'doctor' ? "رد من الطبيب" : "رسالة جديدة من المريضة",
          messageData['text'] ?? "مرفق صورة"
      );
    }
  }


  // Future<void> replyToConsultation(String conId, String responseText) async {
  //   await _firestore.collection('consultations').doc(conId).update({
  //     'response': responseText,
  //     'status': 'answered',
  //     'timestamp_reply': FieldValue.serverTimestamp(),
  //   });
  // }

  Future<Map<String, dynamic>> getPatientFullSummary(String patientId) async {

    final userDoc = await _firestore
        .collection('PregnantWomen')
        .doc(patientId)
        .get();

    final healthRecords = await _firestore
        .collection('PregnantWomen')
        .doc(patientId)
        .collection('HealthRecords')
        .orderBy('createdAt', descending: true)
        .limit(3)
        .get();

    final mealLogs = await _firestore
        .collection('PregnantWomen')
        .doc(patientId)
        .collection('MealLogs')
        .orderBy('createdAt', descending: true)
        .limit(5)
        .get();

    return {
      'profile': userDoc.data() ?? {},
      'records': healthRecords.docs.map((e) => e.data()).toList(),
      'meals': mealLogs.docs.map((e) => e.data()).toList(),
    };
  }

  Stream<List<ConsultationModel>> getConsultationsForWoman(String userId) {
    return _firestore
        .collection('consultations')
        .where('pr_id', isEqualTo: userId)
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) =>
        snapshot.docs.map((doc) => ConsultationModel.fromFirestore(doc)).toList());
  }

  Stream<List<ConsultationModel>> getConsultationsForDoctor(String doctorId) {
    return _firestore
        .collection('consultations')
        .where('d_id', isEqualTo: doctorId)
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) =>
        snapshot.docs.map((doc) => ConsultationModel.fromFirestore(doc)).toList());
  }

  Future<List<Map<String, dynamic>>> getAllDoctors() async {
    final snapshot = await _firestore
        .collection('Doctors')
        .where('isActive', isEqualTo: true)
        .orderBy('rating', descending: true)
        .get();

    return snapshot.docs.map((doc) {
      final data = doc.data();

      return {
        'uid': doc.id,
        'Name': data['Name'] ?? 'طبيب',
        'rating': (data['rating'] ?? 0.0).toDouble(),
        'rating_count': (data['rating_count'] ?? 0),
        'isActive': data['isActive'] ?? true, // اختياري
      };
    }).toList();
  }

  Future<void> rateConsultation(String conId, String doctorId, double rating) async {
    final DocumentReference conRef = _firestore.collection('consultations').doc(conId);
    final DocumentReference docRef = _firestore.collection('Doctors').doc(doctorId);

    try {
      await _firestore.runTransaction((transaction) async {
        final conSnapshot = await transaction.get(conRef);
        if (!conSnapshot.exists) {
          throw Exception("الاستشارة غير موجودة");
        }
        final conData = conSnapshot.data() as Map<String, dynamic>;
        final String status = conData['status'] ?? '';
        final bool isAlreadyRated = conData['is_rated'] ?? false;
        if (status != 'answered') {
          throw Exception("لا يمكن تقييم استشارة لم يتم الرد عليها بعد");
        }
        if (isAlreadyRated) {
          throw Exception("لقد قمت بتقييم هذه الاستشارة مسبقاً");
        }
        final docSnapshot = await transaction.get(docRef);
        if (!docSnapshot.exists) {
          throw Exception("بيانات الطبيب غير موجودة");
        }
        final docData = docSnapshot.data() as Map<String, dynamic>;
        double oldRating = (docData['rating'] ?? 0.0).toDouble();
        int ratingCount = (docData['rating_count'] ?? 0).toInt();
        double newAverageRating = ((oldRating * ratingCount) + rating) / (ratingCount + 1);
        transaction.update(conRef, {
          'rating': rating,
          'is_rated': true,
        });
        transaction.update(docRef, {
          'rating': newAverageRating,
          'rating_count': ratingCount + 1,
        });
      });
    } catch (e) {

      rethrow;
    }
  }
}