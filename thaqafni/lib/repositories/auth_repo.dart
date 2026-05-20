// import 'package:firebase_auth/firebase_auth.dart';
//
// class AuthRepository {
//   // تعريف نسخة الفايربيس التي سنتعامل معها
//   final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;
//
//   // دالة إنشاء الحساب (Sign Up)
//   Future<User?> signUp({
//     required String email,
//     required String password,
//   }) async {
//     try {
//       // محاولة إنشاء الحساب في فايربيس
//       final UserCredential credential = await _firebaseAuth
//           .createUserWithEmailAndPassword(email: email, password: password);
//
//       // إرجاع بيانات المستخدم بعد النجاح
//       return credential.user;
//     } on FirebaseAuthException catch (e) {
//       // هنا نتعامل مع أخطاء فايربيس المشهورة (مثل إيميل مستخدم مسبقاً)
//       print("خطأ في فايربيس: ${e.code}");
//       rethrow; // نمرر الخطأ لنعالجه لاحقاً في الـ Bloc
//     } catch (e) {
//       // أي خطأ آخر غير متوقع
//       print("خطأ غير متوقع: $e");
//       rethrow;
//     }
//   }
// }
