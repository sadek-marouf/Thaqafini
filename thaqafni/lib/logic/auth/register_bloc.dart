import 'package:bloc/bloc.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:meta/meta.dart';
import 'package:thaqafni/models/user_models.dart';
import '../../repositories/registr_repo.dart';

part 'register_event.dart';
part 'register_state.dart';

class RegisterBloc extends Bloc<RegisterEvent, RegisterState> {
  final RegistrationRepository repo;

  RegisterBloc(this.repo) : super(RegisterInitial()) {
    on<OnRegister>((event, emit) async {

      // 1. التحقق من صيغة البريد الإلكتروني يدوياً (Regex)
      final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
      if (!emailRegex.hasMatch(event.user.email)) {
        return emit(RegisterError(message: "صيغة البريد الإلكتروني غير صحيحة"));
      }

      // 2. التحقق من قوة كلمة المرور (مثلاً: 8 أحرف على الأقل)
      if (event.password.length < 8) {
        return emit(RegisterError(message: "كلمة المرور يجب أن تكون 8 أحرف على الأقل"));
      }

      emit(RegisterLoading());

      try {
        await repo.registerNewUser(event.user, event.password);
        emit(RegisterSuccess(role: event.user.role));
      } on FirebaseAuthException catch (e) {
        String errorMsg = _mapFirebaseError(e.code);
        emit(RegisterError(message: errorMsg));
      } catch (e) {
        emit(RegisterError(message: "حدث خطأ غير متوقع: ${e.toString()}"));
      }
    });
    // داخل constructor الـ RegisterBloc أضف المعالج الجديد:

    on<OnGuestRegister>((event, emit) async {
      // يمكنك استخدام نفس التحققات الموجودة في OnRegister
      final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
      if (!emailRegex.hasMatch(event.user.email)) {
        return emit(RegisterError(message: "صيغة البريد الإلكتروني غير صحيحة"));
      }
      if (event.password.length < 8) {
        return emit(RegisterError(message: "كلمة المرور يجب أن تكون 8 أحرف على الأقل"));
      }

      emit(RegisterLoading());

      try {
        // استدعاء الدالة الجديدة للضيف
        await repo.registerAsGuest(event.user, event.password);
        emit(RegisterSuccess(role: "Guest")); // نرسل Role مختلف للتمييز في الـ UI
      } on FirebaseAuthException catch (e) {
        emit(RegisterError(message: _mapFirebaseError(e.code)));
      } catch (e) {
        emit(RegisterError(message: "حدث خطأ: ${e.toString()}"));
      }
    });
  }

  // دالة مساعدة لفصل منطق رسائل الخطأ (Clean Code)
  String _mapFirebaseError(String errorCode) {
    switch (errorCode) {
      case 'invalid-email':
        return "صيغة البريد الإلكتروني غير صحيحة";
      case 'email-already-in-use':
        return "هذا البريد الإلكتروني مسجل مسبقاً، حاول تسجيل الدخول";
      case 'weak-password':
        return "كلمة المرور ضعيفة جداً، حاول استخدام مزيج من الحروف والأرقام";
      case 'network-request-failed':
        return "يرجى التحقق من اتصالك بالإنترنت";
      default:
        return "حدث خطأ في عملية التسجيل، حاول مرة أخرى";
    }
  }
}