import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';

import '../../models/DietaryPlanModel.dart';
import '../../models/ExerciseModel.dart';
import '../../models/Nutrition Model.dart';
import '../../repositories/care_repo.dart';

part 'advice_event.dart';
part 'advice_state.dart';

class AdviceBloc extends Bloc<AdviceEvent, AdviceState> {
  final CareRepository repo;

  AdviceBloc(this.repo) : super(AdviceLoading()) {
    on<OnLoadAdvice>(_onLoadAdvice);
    on<OnAnalyzeMealImage>(_onAnalyzeMeal);
    on<OnConfirmEatMeal>(_onConfirmEatMeal);
  }

  Future<void> _onLoadAdvice(
      OnLoadAdvice event,
      Emitter<AdviceState> emit,
      ) async {
    emit(AdviceLoading());

    try {
      // 1. جلب البيانات الأساسية
      final record = await repo.getLastHealthRecord();
      final nutrition = await repo.getNutritionSuggestions();
      final weeklyInfo = await repo.getWeeklyPregnancyInfo();
      final motivation = await repo.getRandomMotivationalAdvice();
      final activePlan = await repo.getMatchingDietPlan();
      final consumedToday = await repo.getTodayConsumedCalories();


      final int currentWeek = await repo.getCurrentPregnancyWeek();


      final String statusFromDb = record['status']?.toString() ?? 'غير محدد';

      int riskInt;
      String riskStatus;


      if (statusFromDb == "طبيعي") {
        riskInt = 0;
        riskStatus = "مستقرة";
      } else if (statusFromDb == "عالي الخطورة") {
        riskInt = 2;
        riskStatus = "خطرة (تحتاج متابعة دقيقة)";
      } else {

        riskInt = 0;
        riskStatus = "غير محدد (لا يوجد فحص مؤخراً)";
      }

      final filteredExercises = await repo.getFilteredExercises(currentWeek, riskInt);
      emit(
        AdviceLoaded(
          status: riskStatus,
          nutritionPlans: nutrition,
          exercises: filteredExercises,
          weeklyInfo: weeklyInfo,
          motivationalMessage: motivation,
          activePlan: activePlan,
          consumedCalories: consumedToday,

        ),
      );

    } catch (e) {
      print("Error Loading Advice: $e");
      emit(AdviceError("خطأ في تحميل البيانات الصحية"));
    }
  }
  Future<void> _onAnalyzeMeal(
      OnAnalyzeMealImage event,
      Emitter<AdviceState> emit,
      ) async {
    final currentState = state;

    if (currentState is AdviceLoaded) {
      // 1. إظهار مؤشر التحميل
      emit(currentState.copyWith(isAnalyzing: true));

      try {
        // 2. رفع الصورة إلى Cloudinary أولاً للحصول على الرابط
        // ملاحظة: تأكد أن دالة uploadToCloudinary موجودة في الـ Repository
        final String? uploadedImageUrl = await repo.uploadToCloudinary(event.imagePath);

        // 3. تحليل محتوى الصورة عبر الـ API
        final result = await repo.analyzeMealPhoto(event.imagePath);

        String guidance = "";

        if (result != null) {
          // جلب السجل الصحي الحالي للتحقق من السكر والضغط
          final lastRecord = await repo.getLastHealthRecord();

          double sugar = double.tryParse(lastRecord['blood_sugar']?.toString() ?? '0') ?? 0;
          int systolic = int.tryParse(lastRecord['systolic_bp']?.toString() ?? '0') ?? 0;

          bool isUserSugarHigh = sugar >= 7.0;
          bool isMealSugarHigh = result.sugarLevel.toLowerCase() == 'high';
          bool isUserPressureHigh = systolic >= 140;
          bool isMealSaltHigh = result.saltLevel.toLowerCase() == 'high';

          // منطق النصيحة الطبية
          if (isUserSugarHigh && isMealSugarHigh) {
            guidance = "⚠️ تنبيه: مستوى السكر لديكِ مرتفع حالياً (${sugar})، وهذه الوجبة غنية بالسكريات. لا ننصح بها.";
          } else if (isUserPressureHigh && isMealSaltHigh) {
            guidance = "⚠️ تنبيه: ضغط دمك مرتفع (${systolic})، وهذه الوجبة غنية بالأملاح. يفضل تجنبها.";
          } else {
            guidance = "✅ الوجبة متوافقة مع حالتكِ الصحية.";
          }

          // حساب السعرات بناءً على الخطة
          final int targetCalories = currentState.activePlan?.dailyCalories ?? 2000;
          final int mealCalories = int.tryParse(result.calories.toString()) ?? 0;
          double percentage = (mealCalories / targetCalories) * 100;

          guidance += "\n\n📊 تحليل الخطة: هذه الوجبة تغطي ${percentage.toStringAsFixed(1)}% من حصتك اليومية ($targetCalories سعرة).";

          if (percentage > 40) {
            guidance += "\n💡 ملاحظة: هذه الوجبة دسمة، حاولي تقليل السعرات في الوجبة القادمة.";
          }
        }

        // 4. تحديث الحالة بالنتائج ورابط الصورة الجديد
        emit(
          currentState.copyWith(
            isAnalyzing: false,
            analyzedMeal: result,
            healthGuidance: guidance,
            tempImageUrl: uploadedImageUrl, // تخزين الرابط مؤقتاً ليتم استخدامه عند ConfirmEatMeal
          ),
        );
      } catch (e) {
        print("Error during meal analysis or upload: $e");
        emit(currentState.copyWith(isAnalyzing: false));
      }
    }
  }

  Future<void> _onConfirmEatMeal(OnConfirmEatMeal event, Emitter<AdviceState> emit) async {
    final currentState = state;

    if (currentState is AdviceLoaded) {
      try {
        // 1. استدعاء دالة الحفظ مع تمرير رابط الصورة المخزن في الحالة
        await repo.saveMealLog(
          event.meal,
          event.guidance,
          currentState.tempImageUrl, // الرابط القادم من Cloudinary والمخزن في الـ State
        );

        // 2. تحديث عداد السعرات لليوم الحالي
        final int mealCals = int.tryParse(event.meal.calories.toString()) ?? 0;
        final int updatedTotal = currentState.consumedCalories + mealCals;

        // 3. تحديث الحالة وتصفير بيانات التحليل المؤقتة ورابط الصورة
        emit(currentState.copyWith(
          consumedCalories: updatedTotal,
          analyzedMeal: null,
          healthGuidance: null,
          tempImageUrl: null, // تصفير الرابط ليكون جاهزاً للوجبة القادمة
        ));
      } catch (e) {
        print("Error confirming meal: $e");
        // اختياري: يمكنك إضافة حالة خطأ هنا إذا فشل الحفظ
      }
    }
  }
}