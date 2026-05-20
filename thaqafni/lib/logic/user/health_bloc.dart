import 'dart:io';
import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';
import '../../repositories/health_repo.dart';

part 'health_event.dart';
part 'health_state.dart';

class HealthBloc extends Bloc<HealthEvent, HealthState> {
  final HealthRepository repo;

  HealthBloc(this.repo) : super(HealthInitial()) {
    on<OnAddRecord>(_onAddRecord);
    on<OnUploadOnlyDocument>(_onUpload);
    on<OnAddGeneticRecord>(_onGenetic);
    // تسجيل الحدث الجديد هنا
    on<OnUpdateProfile>(_onUpdateProfile);
    on<OnGetRandomAdvice>(_onGetRandomAdvice);
  }

  // الدالة الجديدة لتحديث المعلومات الأساسية فقط
  Future<void> _onUpdateProfile(OnUpdateProfile event, Emitter<HealthState> emit) async {
    emit(HealthLoading());
    try {
      // تحديث البيانات في مكانها المنفصل (البروفايل) فقط
      await repo.updateBasicHealthData(
        weight: event.weight,
        numberOfChildren: event.numberOfChildren,

      );
      emit(HealthSuccess()); // لن يظهر سجل جديد في الواجهة
    } catch (e) {
      emit(HealthError(message: e.toString()));
    }
  }

  Future<void> _onAddRecord(OnAddRecord event, Emitter<HealthState> emit) async {
    emit(HealthLoading());
    try {
      // 1. جلب آخر سجل للمقارنة (مستقل تماماً عن البروفايل)
      final last = await repo.getLastHealthRecord();
      List<String> diffs = [];

      if (last != null) {
        final lastWeight = (last['weight'] as num?)?.toDouble();
        final lastSys = last['systolic_bp'] as num?;
        final lastBs = (last['blood_sugar'] as num?)?.toDouble();

        // مقارنة الوزن
        if (lastWeight != null && event.weight != lastWeight) {
          final diff = event.weight - lastWeight;
          diffs.add("الوزن: ${diff > 0 ? '+' : ''}${diff.toStringAsFixed(1)}");
        }
        // مقارنة الضغط العالي
        if (lastSys != null && event.systolic != lastSys) {
          diffs.add("الضغط: ${event.systolic > lastSys ? 'مرتفع مقارنة بالفحص السابق' : 'منخفض مقارنة بالفحص السابق'}");
        }
        // مقارنة سكر الدم
        if (lastBs != null && event.bs != lastBs) {
          diffs.add("السكر: ${event.bs > lastBs ? 'مرتفع مقارنة بالفحص السابق' : 'منخفض مقارنة بالفحص السابق'}");
        }
      }

      String comparison = diffs.isEmpty ? "مستقر مقارنة بالسابق" : diffs.join(" | ");

      // 2. الحصول على التنبؤ من الـ AI
      final result = await repo.getMaternalPrediction(
        age: event.age,
        systolic: event.systolic,
        diastolic: event.diastolic,
        bs: event.bs,
        temp: (event.temp * 1.8) + 32, // التحويل للفهرنهايت مطلوب من السيرفر
        heartRate: event.heartRate,
      );

      if (result.containsKey('error')) {
        emit(HealthError(message: result['error']));
        return;
      }

      // 3. تحليل النتائج وتحديد التوصية
      int risk = result['risk_level'];
      String status = risk >= 2 ? "عالي الخطورة" : (risk == 1 ? "متوسط" : "طبيعي");

      // إضافة منطق التوصية الذي كان مفقوداً
      String recommendation = risk >= 2
          ? "تنبيه: الحالة تستدعي مراجعة الطبيب المختص فوراً والراحة التامة."
          : (risk == 1 ? "يرجى مراقبة ضغط الدم والسكر يومياً والالتزام بحمية غذائية." : "حالتك ممتازة، استمري في المتابعة الدورية والتغذية السليمة.");

      // 4. حساب BMI اللحظي للفحص
      double bmi = event.weight / ((event.height / 100) * (event.height / 100));

      // 5. حفظ السجل في مجموعة الفحوصات الطبية المنفصلة
      await repo.saveHealthRecord({
        'type': 'Maternal_Health',
        'status': status,
        'weight': event.weight,
        'systolic_bp': event.systolic,
        'diastolic_bp': event.diastolic,
        'blood_sugar': event.bs,
        'bmi': bmi.toStringAsFixed(1),
        'recommendation': recommendation, // تم الإصلاح: لن تظهر null الآن
        'comparison': comparison,
      });

      emit(HealthSuccess());
    } catch (e) {
      emit(HealthError(message: e.toString()));
    }
  }
  Future<void> _onGetRandomAdvice(OnGetRandomAdvice event, Emitter<HealthState> emit) async {
    // ملاحظة: قد لا نرغب بإظهار Loading شاشة كاملة للنصيحة لكي لا نزعج المستخدم
    try {
      final advice = await repo.getRandomMotivationalAdvice();
      emit(AdviceLoaded(advice));
    } catch (e) {
      emit(HealthError(message: "تعذر جلب النصيحة"));
    }
  }
  // باقي الدوال (_onUpload و _onGenetic) تبقى كما هي...
  Future<void> _onUpload(OnUploadOnlyDocument event, Emitter<HealthState> emit) async {
    emit(HealthLoading());
    try {
      await repo.uploadAndSaveDocument(event.file, event.note);
      emit(HealthSuccess());
    } catch (e) {
      emit(HealthError(message: e.toString()));
    }
  }

  Future<void> _onGenetic(OnAddGeneticRecord event, Emitter<HealthState> emit) async {
    emit(HealthLoading());
    try {
      final res = await repo.getGeneticPrediction(
        age: event.age,
        familyHistory: event.familyHistory,
        hemoglobin: event.hemoglobin,
        fetalHemoglobin: event.fetalHemoglobin,
        sweatChloride: event.sweatChloride,
        sickledRbcPercent: event.sickledRbcPercent,
      );

      if (res.containsKey('error')) {
        emit(HealthError(message: res['error']));
        return;
      }

      await repo.saveHealthRecord({
        'type': 'Genetic_Analysis',
        'diagnosis_ar': res['diagnosis_ar'],
        'confidence': res['confidence'],
        'recommendation': "راجعي المختص",
      });

      emit(HealthSuccess());
    } catch (e) {
      emit(HealthError(message: e.toString()));
    }
  }
}