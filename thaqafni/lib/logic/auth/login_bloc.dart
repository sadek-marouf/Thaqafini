import 'package:bloc/bloc.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:meta/meta.dart';
import '../../repositories/login_repo.dart';

part 'login_event.dart';
part 'login_state.dart';

class LoginBloc extends Bloc<LoginEvent, LoginState> {
  final LoginRepository repo;

  LoginBloc(this.repo) : super(LoginInitial()) {
    on<OnLogin>((event, emit) async {
      emit(LoginLoading());

      try {
        // 1. محاولة تسجيل الدخول (سترمي خطأ إذا لم يكن الإيميل مفعلاً)
        UserCredential userCredential = await repo.signIn(event.email, event.password);

        // 2. إذا نجح تسجيل الدخول والتحقق، نكمل الإجراءات
        await repo.saveDeviceToken();
        final userData = await repo.getUserData(userCredential.user!.uid);

        if (userData != null) {
          String role = userData['Role'] ?? 'Pregnant';
          bool isProfileComplete = true;
          bool isGuest = false  ;

          if (role == 'Pregnant') {
            isProfileComplete = userData['isProfileComplete'] ?? false;
            isGuest = userData['isGuest'] ?? false ;
          }

          emit(LoginSuccess(role, isProfileComplete , isGuest));
        } else {
          emit(LoginError(message: "لم يتم العثور على بيانات المستخدم في قاعدة البيانات"));
        }

      } on FirebaseAuthException catch (e) {
        // معالجة أخطاء فايربيس المعروفة
        String errorMessage = _mapFirebaseError(e.code);
        emit(LoginError(message: errorMessage));

      } catch (e) {
        // هنا سيتم التقاط الخطأ النصي الذي رميناه في الـ Repository
        // مثل: "يرجى تفعيل حسابك من خلال الرابط..."
        emit(LoginError(message: e.toString()));
      }
    });
  }

  // دالة مساعدة لتنظيف الكود (Clean Code)
  String _mapFirebaseError(String errorCode) {
    if (errorCode == 'user-not-found' || errorCode == 'invalid-credential') {
      return "البريد الإلكتروني أو كلمة المرور غير صحيحة";
    } else if (errorCode == 'wrong-password') {
      return "كلمة المرور خاطئة";
    } else if (errorCode == 'invalid-email') {
      return "صيغة البريد الإلكتروني غير صحيحة";
    } else if (errorCode == 'user-disabled') {
      return "تم تعطيل هذا الحساب من قبل الإدارة";
    }
    return "حدث خطأ أثناء تسجيل الدخول، يرجى المحاولة لاحقاً";
  }
}