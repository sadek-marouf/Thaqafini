part of 'advice_bloc.dart';

@immutable
sealed class AdviceEvent {}

class OnLoadAdvice extends AdviceEvent {}

class OnAnalyzeMealImage extends AdviceEvent {

  final String imagePath;

  OnAnalyzeMealImage(this.imagePath);
}
// حدث جديد لتأكيد تناول الوجبة
class OnConfirmEatMeal extends AdviceEvent {
  final NutritionModel meal;
  final String guidance;
  OnConfirmEatMeal(this.meal, this.guidance);
}