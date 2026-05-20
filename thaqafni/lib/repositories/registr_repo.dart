import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_models.dart';

class RegistrationRepository {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> registerNewUser(UserRegistrationModel userData, String password) async {

    UserCredential credential = await _auth.createUserWithEmailAndPassword(
      email: userData.email,
      password: password,
    );
    await credential.user?.sendEmailVerification();
    String collectionPath = userData.role == 'Doctor' ? 'Doctors' : 'PregnantWomen';


    Map<String, dynamic> dataToSave = userData.toMap();


    if (userData.role == 'Pregnant') {
      dataToSave['isProfileComplete'] = false;
    }

    await _firestore.collection(collectionPath).doc(credential.user!.uid).set(
      dataToSave,
    );
  }
  // أضف هذه الدالة داخل class RegistrationRepository
  Future<void> registerAsGuest(UserRegistrationModel userData, String password) async {
    UserCredential credential = await _auth.createUserWithEmailAndPassword(
      email: userData.email,
      password: password,
    );
    await credential.user?.sendEmailVerification();

    // الضيف دائماً يتم حفظه كـ Pregnant ولكن بحالة غير مكتملة
    Map<String, dynamic> dataToSave = userData.toMap();
    dataToSave['isGuest'] = true; // علامة لتمييزه كضيف
    dataToSave['isProfileComplete'] = false;

    await _firestore.collection('PregnantWomen').doc(credential.user!.uid).set(
      dataToSave,
    );
  }
}