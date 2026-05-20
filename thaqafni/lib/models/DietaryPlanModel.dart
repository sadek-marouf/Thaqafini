class DietaryPlanModel {
  final String id; // docId في فايربيس

  final String planId;
  final String titleAr;

  final int minWeek;
  final int maxWeek;

  final int dailyCalories;

  final String focusNutrient;
  final String medicalImportance;

  final List<String> recommendedFoods;
  final List<String> prohibitedFoods;
  final List<String> dailyTips;

  final Map<String, dynamic> specialNotes;

  DietaryPlanModel({
    required this.id,
    required this.planId,
    required this.titleAr,
    required this.minWeek,
    required this.maxWeek,
    required this.dailyCalories,
    required this.focusNutrient,
    required this.medicalImportance,
    required this.recommendedFoods,
    required this.prohibitedFoods,
    required this.dailyTips,
    required this.specialNotes,
  });

  /// 🔥 from Firestore
  factory DietaryPlanModel.fromMap(
      Map<String, dynamic> map, String id) {
    return DietaryPlanModel(
      id: id,
      planId: map['plan_id'] ?? '',
      titleAr: map['title_ar'] ?? '',
      minWeek: map['min_week'] ?? 0,
      maxWeek: map['max_week'] ?? 0,
      dailyCalories: map['daily_calories'] ?? 0,
      focusNutrient: map['focus_nutrient'] ?? '',
      medicalImportance: map['medical_importance'] ?? '',
      recommendedFoods:
      List<String>.from(map['recommended_foods'] ?? []),
      prohibitedFoods:
      List<String>.from(map['prohibited_foods'] ?? []),
      dailyTips: List<String>.from(map['daily_tips'] ?? []),
      specialNotes:
      Map<String, dynamic>.from(map['special_notes'] ?? {}),
    );
  }

  /// 🔥 to Firestore
  Map<String, dynamic> toMap() {
    return {
      'plan_id': planId,
      'title_ar': titleAr,
      'min_week': minWeek,
      'max_week': maxWeek,
      'daily_calories': dailyCalories,
      'focus_nutrient': focusNutrient,
      'medical_importance': medicalImportance,
      'recommended_foods': recommendedFoods,
      'prohibited_foods': prohibitedFoods,
      'daily_tips': dailyTips,
      'special_notes': specialNotes,
    };
  }
}