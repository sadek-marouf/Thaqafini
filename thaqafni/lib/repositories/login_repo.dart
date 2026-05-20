import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

class LoginRepository {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;


  Future<UserCredential> signIn(String email, String password) async {
    UserCredential credential = await _auth.signInWithEmailAndPassword(
        email: email, password: password);

    // تحديث حالة المستخدم من السيرفر للتأكد إذا كان قد ضغط على الرابط أم لا
    // await credential.user?.reload();
    // User? user = _auth.currentUser;
    //
    // if (user != null && !user.emailVerified) {
    //   // إذا لم يتم التحقق، نقوم بتسجيل الخروج فوراً ورمي خطأ مخصص
    //   await _auth.signOut();
    //   throw "يرجى تفعيل حسابك من خلال الرابط المرسل لبريدك الإلكتروني أولاً.";
    // }


    return credential;
  }
  Future<void> resendVerificationEmail() async {
    User? user = _auth.currentUser;
    if (user != null && !user.emailVerified) {
      await user.sendEmailVerification();
    } else {
      throw "الحساب مفعل بالفعل أو المستخدم غير مسجل.";
    }
  }



  Future<void> saveDeviceToken() async {
    User? user = _auth.currentUser;
    if (user == null) return;
    String? token = await FirebaseMessaging.instance.getToken();
    if (token == null) return;
    var womanDoc = await _firestore.collection('PregnantWomen').doc(user.uid).get();
    if (womanDoc.exists) {
      await _firestore.collection('PregnantWomen').doc(user.uid).update({
        'fcmToken': token,});
    } else {var doctorDoc = await _firestore.collection('Doctors').doc(user.uid).get();
      if (doctorDoc.exists) {
        await _firestore.collection('Doctors').doc(user.uid).update({'fcmToken': token,});}
      else {
        var adminDoc = await _firestore.collection('Admin').doc(user.uid).get();
        if (adminDoc.exists) {
          await _firestore.collection('Admin').doc(user.uid).update({'fcmToken': token});
        }}}
    print("تم حفظ التوكن بنجاح: $token");
  }


  Future<Map<String, dynamic>?> getUserData(String uid) async {
    var userDoc = await _firestore.collection('PregnantWomen').doc(uid).get();
    if (!userDoc.exists) {
      userDoc = await _firestore.collection('Doctors').doc(uid).get();
    }
    if (!userDoc.exists) {
      userDoc = await _firestore.collection('Admin').doc(uid).get();
    }
    return userDoc.data();
  }

  Future<void> resetPassword(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (e) {
      throw e.message ?? "حدث خطأ أثناء محاولة إرسال رابط استعادة كلمة المرور";
    }
  }
  Future<Map<String,dynamic>?> getCurrentUserData()async{
    User? user = _auth.currentUser ;
    if(user != null){
      var doc = await _firestore.collection('PregnantWomen').doc(user.uid).get() ;
      if(doc.exists) return doc.data() ;
      doc = await _firestore.collection('Doctors').doc(user.uid).get();
      if (doc.exists) return doc.data();
      doc=await _firestore.collection('Admin').doc(user.uid).get() ;
      if (doc.exists) return doc.data();

    }
    return null ;

  }
  Future<void> updateNotificationSetting(String uid, String key, bool value) async {
    await FirebaseFirestore.instance.collection('PregnantWomen').doc(uid).update({
      key: value,
    });
  }
  // دالة تحديث بيانات المسؤول (Admin)
  Future<void> updateAdminProfile({
    required String uid,
    required String name,
    required String phone,
  }) async {
    try {
      await _firestore.collection('Admin').doc(uid).update({
        'Name': name,
        'Phone': phone,
      });
    } catch (e) {
      throw "فشل تحديث بيانات المسؤول: $e";
    }
  }
  Future<void> UpdateProfile({
    required String uid  ,
    required String name ,
    required String phone ,
    required int age ,
    required DateTime lmp

}) async{
    await _firestore.collection("PregnantWomen").doc(uid).update({
      "Name" : name  ,
      "Phone" : phone ,
      "Age" : age ,
      "LMP" : lmp,
      "isProfileComplete": true,
      "isGuest": false,
    });

  }
  Stream<DocumentSnapshot> getUserStream() {
    String? uid = _auth.currentUser?.uid ;
    return _firestore.collection('PregnantWomen').doc(uid).snapshots();
  }
  Future<void> updateDoctorProfile({
    required String uid,
    required String name,
    required String phone,
    required String section,
    required String certificates,
  }) async {
    await FirebaseFirestore.instance.collection('Doctors').doc(uid).update({
      'Name': name,
      'Phone': phone,
      'Section': section,
      'Certificates': certificates,
    });
  }

  // تسجيل الخروج
  Future<void> signOut() async {
    await _auth.signOut();
  }
}