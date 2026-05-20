part of 'consultation_bloc.dart';

@immutable
abstract class ConsultationState {}

class ConsultationInitial extends ConsultationState {}

// حالة التحميل العامة
class ConsultationLoading extends ConsultationState {}

// حالة عرض القائمة (تستخدم للبناء Build)
class ConsultationLoaded extends ConsultationState {
  final List<ConsultationModel> consultations;
  ConsultationLoaded(this.consultations);
}

// حالة "حدث" منفصلة لجلب بيانات المريضة (تستخدم للاستماع Listen فقط)
// لاحظ أنها لا ترث من ConsultationLoaded لكي لا يختلط الأمر على الـ BlocBuilder
class PatientSummaryLoaded extends ConsultationState {
  final Map<String, dynamic> summary;
  PatientSummaryLoaded(this.summary);
}

// حالة النجاح في العمليات (مثل الرد أو التقييم)
class ConsultationOperationSuccess extends ConsultationState {
  final String message;
  ConsultationOperationSuccess(this.message);
}

class ConsultationError extends ConsultationState {
  final String error;
  ConsultationError(this.error);
}
class PatientSummaryLoading extends ConsultationState {}

class ImageUploadingState extends ConsultationState {}