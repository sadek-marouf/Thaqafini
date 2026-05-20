import 'dart:async';
import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:http/http.dart' as http;
import '../models/DietaryPlanModel.dart';
import '../models/ExerciseModel.dart';
import '../models/Nutrition Model.dart';

class CareRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final String _baseUrl = "https://adminthaqafinii-thqaqfiniai.hf.space";

  // جلب آخر سجل صحي
  Future<Map<String, dynamic>> getLastHealthRecord() async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) throw Exception("User not logged in");
    final snapshot = await _firestore
        .collection('PregnantWomen')
        .doc(uid)
        .collection('HealthRecords')
        .where('type', isEqualTo: 'Maternal_Health')
        .orderBy('createdAt', descending: true)
        .limit(1)
        .get(const GetOptions(source: Source.serverAndCache));
    if (snapshot.docs.isEmpty) return {};
    return snapshot.docs.first.data();
  }

  // حساب الأسبوع الحالي من الـ LMP
  Future<int> getCurrentPregnancyWeek() async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return 1;
    try {
      final userDoc = await _firestore.collection('PregnantWomen').doc(uid).get();
      if (!userDoc.exists || userDoc.data()?['LMP'] == null) return 1;
      final Timestamp lmpTimestamp = userDoc.data()?['LMP'];
      final DateTime lmpDate = lmpTimestamp.toDate();
      final int daysPassed = DateTime.now().difference(lmpDate).inDays;
      int currentWeek = (daysPassed ~/ 7) + 1;
      if (currentWeek < 1) currentWeek = 1;
      if (currentWeek > 42) currentWeek = 40;
      return currentWeek;
    } catch (e) { return 1; }
  }

  // جلب الخطة الغذائية بناءً على أسبوع الحمل
  Future<DietaryPlanModel?> getMatchingDietPlan() async {
    try {
      int currentWeek = await getCurrentPregnancyWeek();

      final snapshot = await _firestore
          .collection('DietaryPlans')
          .get();

      for (var doc in snapshot.docs) {
        final plan = DietaryPlanModel.fromMap(doc.data(), doc.id);

        if (currentWeek >= plan.minWeek &&
            currentWeek <= plan.maxWeek) {
          return plan;
        }
      }
    } catch (e) {
      print("Error fetching diet plan: $e");
    }
    return null;
  }

  // دالة جلب اقتراحات التغذية (المستخدمة في البلوك)
  Future<List<NutritionModel>> getNutritionSuggestions() async {
    final snapshot = await _firestore.collection('Nutrition').limit(10).get();
    return snapshot.docs
        .map((doc) => NutritionModel.fromMap(doc.data(), doc.id))
        .toList();
  }

  Future<void> saveMealLog(NutritionModel meal, String healthGuidance, String? imageUrl) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;
    try {
      await _firestore.collection('PregnantWomen').doc(uid).collection('MealLogs').add({
        'mealName': meal.titleAr,
        'calories': meal.calories,
        'protein': meal.protein,
        'sugarLevel': meal.sugarLevel,
        'saltLevel': meal.saltLevel,
        'healthGuidance': healthGuidance,
        'imageUrl': imageUrl,
        'isSafe': !healthGuidance.contains('⚠️'),
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (e) { print("Error saving meal log: $e"); }
  }
  Future<String?> uploadToCloudinary(String imagePath) async {
    final String cloudName = "dpbxilnfe";
    final String uploadPreset = "meals1";

    final url = Uri.parse("https://api.cloudinary.com/v1_1/$cloudName/image/upload");

    try {
      final request = http.MultipartRequest('POST', url)
        ..fields['upload_preset'] = uploadPreset
        ..files.add(await http.MultipartFile.fromPath('file', imagePath));

      final response = await request.send();
      if (response.statusCode == 200) {
        final responseData = await response.stream.toBytes();
        final responseString = String.fromCharCodes(responseData);
        final jsonResponse = jsonDecode(responseString);
        return jsonResponse['secure_url']; // هذا هو الرابط الذي سنخزنه
      }
    } catch (e) {
      print("Cloudinary Upload Error: $e");
    }
    return null;
  }

  // جلب سعرات اليوم
  Future<int> getTodayConsumedCalories() async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return 0;
    try {
      final now = DateTime.now();
      final startOfDay = DateTime(now.year, now.month, now.day);
      final snapshot = await _firestore.collection('PregnantWomen').doc(uid).collection('MealLogs')
          .where('createdAt', isGreaterThanOrEqualTo: startOfDay).get();
      int total = 0;
      for (var doc in snapshot.docs) {
        total += int.tryParse(doc.data()['calories'].toString()) ?? 0;
      }
      return total;
    } catch (e) { return 0; }
  }

  // التمارين المفلترة
  Future<List<ExerciseModel>> getFilteredExercises(int week, int riskLevel) async {
    try {
      int trimester = (week <= 13) ? 1 : (week <= 26 ? 2 : 3);
      final snapshot = await _firestore.collection('Exercises').get();
      List<ExerciseModel> allExercises = snapshot.docs.map((doc) => ExerciseModel.fromMap(doc.data(),doc.id)).toList();
      return allExercises.where((ex) {
        bool isSuitable = ex.suitableTrimester.contains(trimester);
        if (riskLevel >= 2) return isSuitable && ex.intensity.toLowerCase() == 'low';
        return isSuitable;
      }).toList();
    } catch (e) { return []; }
  }

  // معلومات الحمل الأسبوعية
  Future<String> getWeeklyPregnancyInfo() async {
    final snapshot = await _firestore.collection('WeeklyInfo').limit(1).get();
    if (snapshot.docs.isNotEmpty) return snapshot.docs.first.data()['info'] ?? "تابعي تطور طفلك.";
    return "حافظي على شرب الماء بانتظام.";
  }

  // نصيحة تحفيزية
  Future<String> getRandomMotivationalAdvice() async {
    final snapshot = await _firestore.collection('MotivationalAdvice').get();
    if (snapshot.docs.isEmpty) return "أنتِ أم رائعة!";
    var docs = snapshot.docs;
    docs.shuffle();
    return docs.first.data()['tip'] ?? "بداية يوم سعيدة.";
  }

  // تحليل صورة الطعام
  Future<NutritionModel?> analyzeMealPhoto(String imagePath) async {
    try {
      final request = http.MultipartRequest('POST', Uri.parse('$_baseUrl/predict_food'));
      request.files.add(await http.MultipartFile.fromPath('file', imagePath));
      final streamedResponse = await request.send().timeout(const Duration(seconds: 30));
      final response = await http.Response.fromStream(streamedResponse);
      if (response.statusCode != 200) return null;
      final result = json.decode(response.body);
      final String foodLabel = result['main_prediction'];
      final doc = await _firestore.collection('Nutrition').doc(foodLabel).get();
      if (!doc.exists) return null;
      return NutritionModel.fromMap(doc.data()!, doc.id);
    } catch (e) { return null; }
  }
}