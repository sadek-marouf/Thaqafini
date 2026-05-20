class NutritionModel {
  final String id;
  final String titleAr;
  final int calories; // تم تغييرها إلى int لأنها number
  final String protein;
  final bool isSafeForDiabetes; // نوع boolean
  final bool isSafeForHypertension; // نوع boolean
  final String medicalAdvice;
  final String saltLevel;
  final String sugarLevel;
  final String suggestedExerciseType;

  NutritionModel({
    required this.id,
    required this.titleAr,
    required this.calories,
    required this.protein,
    required this.isSafeForDiabetes,
    required this.isSafeForHypertension,
    required this.medicalAdvice,
    required this.saltLevel,
    required this.sugarLevel,
    required this.suggestedExerciseType,
  });

  // تحويل البيانات القادمة من Firestore
  factory NutritionModel.fromMap(Map<String, dynamic> map, String documentId) {
    return NutritionModel(
      id: documentId, // نمرر الـ id الخاص بالمستند هنا
      titleAr: map['title_ar'] ?? '',
      calories: (map['calories'] is int) ? map['calories'] : int.tryParse(map['calories'].toString()) ?? 0,
      protein: map['protein'] ?? '0g',
      isSafeForDiabetes: map['is_safe_for_diabetes'] ?? false,
      isSafeForHypertension: map['is_safe_for_hypertension'] ?? false,
      medicalAdvice: map['medical_advice'] ?? '',
      saltLevel: map['salt_level'] ?? '',
      sugarLevel: map['sugar_level'] ?? '',
      suggestedExerciseType: map['suggested_exercise_type'] ?? '',
    );
  }

  // اختياري: تحويل المودل إلى Map لإرساله لفايربيس مستقبلاً
  Map<String, dynamic> toMap() {
    return {
      'title_ar': titleAr,
      'calories': calories,
      'protein': protein,
      'is_safe_for_diabetes': isSafeForDiabetes,
      'is_safe_for_hypertension': isSafeForHypertension,
      'medical_advice': medicalAdvice,
      'salt_level': saltLevel,
      'sugar_level': sugarLevel,
      'suggested_exercise_type': suggestedExerciseType,
    };
  }
}