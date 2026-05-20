part of 'advice_bloc.dart';

@immutable
sealed class AdviceState {}

class AdviceLoading extends AdviceState {}

class AdviceLoaded extends AdviceState {
  final String status;
  final List<NutritionModel> nutritionPlans;
  final List<ExerciseModel> exercises;
  final String weeklyInfo;
  final String motivationalMessage;

  final DietaryPlanModel? activePlan;
  final String? healthGuidance;
  final bool isAnalyzing;
  final NutritionModel? analyzedMeal;
  final int consumedCalories;
  final int currentWeek;
  final String? tempImageUrl;

  AdviceLoaded({
    required this.status,
    required this.nutritionPlans,
    required this.exercises,
    required this.weeklyInfo,
    required this.motivationalMessage,
    required this.consumedCalories,
    this.currentWeek = 1,
    this.activePlan,
    this.isAnalyzing = false,
    this.analyzedMeal,
    this.healthGuidance,
    this.tempImageUrl,
  });

  AdviceLoaded copyWith({
    String? status,
    List<ExerciseModel>? exercises,
    bool? isAnalyzing,
    NutritionModel? analyzedMeal,
    String? healthGuidance,
    DietaryPlanModel? activePlan,
    int? consumedCalories,
    int? currentWeek,
    String? tempImageUrl,
  }) {
    return AdviceLoaded(
      status: status ?? this.status,
      nutritionPlans: nutritionPlans,
      exercises: exercises ?? this.exercises,
      weeklyInfo: weeklyInfo,
      motivationalMessage: motivationalMessage,
      activePlan: activePlan ?? this.activePlan,
      isAnalyzing: isAnalyzing ?? this.isAnalyzing,
      analyzedMeal: analyzedMeal ?? this.analyzedMeal,
      healthGuidance: healthGuidance ?? this.healthGuidance,
      consumedCalories: consumedCalories ?? this.consumedCalories,
      currentWeek: currentWeek ?? this.currentWeek,
      tempImageUrl: tempImageUrl ?? this.tempImageUrl,
    );
  }
}

class AdviceError extends AdviceState {
  final String message;
  AdviceError(this.message);
}