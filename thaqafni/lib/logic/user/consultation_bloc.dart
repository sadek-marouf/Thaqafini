import 'dart:async';
import 'dart:io';
import 'package:bloc/bloc.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:meta/meta.dart';
import '../../models/ConsultationModel.dart';
import '../../repositories/consultation_repo.dart';

part 'consultation_event.dart';
part 'consultation_state.dart';

class ConsultationBloc extends Bloc<ConsultationEvent, ConsultationState> {
  final ConsultationRepository repository;

  ConsultationBloc(this.repository) : super(ConsultationInitial()) {
    on<WatchConsultations>(_onWatchConsultations);
    on<SendConsultation>(_onSendConsultation);
    on<SendChatMessageEvent>(_onSendChatMessage); // الحدث الجديد للمحادثة
    on<RateDoctorEvent>(_onRateDoctor);
    on<FetchPatientSummary>(_onFetchPatientSummary);
  }

  // 1. مراقبة الاستشارات (Stream)
  Future<void> _onWatchConsultations(
      WatchConsultations event,
      Emitter<ConsultationState> emit,
      ) async {
    emit(ConsultationLoading());

    final stream = event.isDoctor
        ? repository.getConsultationsForDoctor(event.userId)
        : repository.getConsultationsForWoman(event.userId);

    await emit.forEach<List<ConsultationModel>>(
      stream,
      onData: (data) => ConsultationLoaded(data),
      onError: (error, _) => ConsultationError(error.toString()),
    );
  }

  // 2. إرسال استشارة جديدة (مع دعم رفع صورة اختيارية)
  Future<void> _onSendConsultation(
      SendConsultation event,
      Emitter<ConsultationState> emit,
      ) async {
    try {
      // 1. لا نستخدم emit(ConsultationLoading) العامة هنا لأنها ستمسح القائمة من الشاشة
      // إذا أردت إظهار مؤشر تحميل، يفضل إدارته داخل الـ BottomSheet نفسه

      String? imageUrl;
      if (event.imageFile != null) {
        imageUrl = await repository.uploadToCloudinary(event.imageFile!);
        if (imageUrl == null) {
          emit(ConsultationError("فشل رفع الصورة، يرجى المحاولة لاحقاً"));
          return;
        }
      }

      if (imageUrl != null && event.consultation.messages.isNotEmpty) {
        event.consultation.messages[0]['image_url'] = imageUrl;
      }

      // 2. تنفيذ عملية الإرسال
      await repository.requestConsultation(event.consultation);

      // 3. الحل الذكي: بدلاً من Success جامدة، نعيد تشغيل الـ Stream فوراً
      // هذا يضمن أن الـ Bloc يعود لحالة ConsultationLoaded بالبيانات الجديدة
      add(WatchConsultations(event.consultation.prId, isDoctor: false));

    } catch (e) {
      emit(ConsultationError(e.toString()));
    }
  }

  // 3. إرسال رسالة داخل المحادثة (للتبادل بين الطبيب والمريضة)
  Future<void> _onSendChatMessage(
      SendChatMessageEvent event,
      Emitter<ConsultationState> emit,
      ) async {
    try {
      // لا نغير الحالة لـ Loading كاملة لكي لا تختفي رسائل الشات،
      // يمكن استخدام حالة فرعية إذا أردت إظهار مؤشر تحميل صغير
      if (event.senderRole == 'doctor') {
        final String? currentUserId = FirebaseAuth.instance.currentUser?.uid;

        if (currentUserId != null) {
          // نستخدم الدالة الموجودة في الريبو للتحقق من isActive
          bool active = await repository.isDoctorActive(currentUserId);

          if (!active) {
            emit(ConsultationError("عذراً، لا يمكنك الرد لأن حسابك غير نشط حالياً."));
            return; // التوقف عن تنفيذ الإرسال
          }
        }
      }
      String? imageUrl;
      if (event.imageFile != null) {
        imageUrl = await repository.uploadToCloudinary(event.imageFile!);
      }

      final messageData = {
        'sender_role': event.senderRole,
        'text': event.text,
        'image_url': imageUrl,
        'timestamp': DateTime.now(), // سيقوم الريبو بتحويله لـ Timestamp
      };

      await repository.sendMessage(event.conId, messageData ,event.receiverId);
      // لا نحتاج لـ emit(Success) هنا لأن الـ Stream سيقوم بتحديث الواجهة تلقائياً
    } catch (e) {
      emit(ConsultationError(e.toString()));
    }
  }

  // 4. تقييم الطبيب
  Future<void> _onRateDoctor(
      RateDoctorEvent event,
      Emitter<ConsultationState> emit,
      ) async {
    try {
      await repository.rateConsultation(event.conId, event.doctorId, event.rating);
      emit(ConsultationOperationSuccess("شكراً لتقييمك"));
    } catch (e) {
      emit(ConsultationError(e.toString()));
    }
  }

  // 5. جلب ملخص بيانات المريضة (للطبيب)
  Future<void> _onFetchPatientSummary(
      FetchPatientSummary event,
      Emitter<ConsultationState> emit,
      ) async {
    emit(PatientSummaryLoading());
    try {
      final summary = await repository.getPatientFullSummary(event.patientId);
      emit(PatientSummaryLoaded(summary));
    } catch (e) {
      emit(ConsultationError(e.toString()));
    }
  }
}