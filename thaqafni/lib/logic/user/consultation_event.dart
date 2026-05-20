part of 'consultation_bloc.dart';

@immutable
abstract class ConsultationEvent {}

// بدء مراقبة الاستشارات (Stream)
class WatchConsultations extends ConsultationEvent {
  final String userId;
  final bool isDoctor; // أضفنا هذا الحقل للتفريق
  WatchConsultations(this.userId, {this.isDoctor = false});
}

// إرسال استشارة جديدة

// تقييم الطبيب
class RateDoctorEvent extends ConsultationEvent {
  final String conId;      // معرف الاستشارة (الوثيقة في Firestore)
  final String doctorId;   // معرف الطبيب
  final double rating;     // قيمة التقييم

  RateDoctorEvent(this.conId, this.doctorId, this.rating);
}

// حدث داخلي لاستقبال البيانات من الـ Repository Stream
class _OnConsultationsUpdated extends ConsultationEvent {
  final List<ConsultationModel> consultations;
  _OnConsultationsUpdated(this.consultations);
}
class FetchPatientSummary extends ConsultationEvent {
  final String patientId;
  FetchPatientSummary(this.patientId);
}

// حدث الرد على الاستشارة (يستدعيه الطبيب)
class ReplyToConsultationEvent extends ConsultationEvent {
  final String conId;
  final String response;
  ReplyToConsultationEvent(this.conId, this.response);
}
// إرسال استشارة جديدة (البداية) - أضفنا خيار الملف
class SendConsultation extends ConsultationEvent {
  final ConsultationModel consultation;
  final File? imageFile; // للملف المختار من الجهاز
  SendConsultation(this.consultation, {this.imageFile});
}

// إرسال رسالة داخل المحادثة (بديل لـ ReplyToConsultationEvent)
class SendChatMessageEvent extends ConsultationEvent {
  final String conId;
  final String senderRole; // 'doctor' أو 'patient'
  final String text;
  final String receiverId;
  final File? imageFile; // إذا أراد إرسال صورة في الشات

  SendChatMessageEvent({
    required this.conId,
    required this.receiverId,
    required this.senderRole,
    this.text = "",
    this.imageFile
  });
}