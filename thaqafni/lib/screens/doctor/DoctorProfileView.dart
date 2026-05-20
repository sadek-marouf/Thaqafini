import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import '../../repositories/login_repo.dart';

class DoctorProfileView extends StatelessWidget {
  const DoctorProfileView({super.key});

  // الألوان المهنية المختارة
  final Color doctorPrimary = const Color(0xFF2C3E50); // كحلي غامق رسمي
  final Color doctorSecondary = const Color(0xFF5D6D7E); // رمادي مزرق
  final Color doctorBg = const Color(0xFFF4F6F7); // خلفية باهتة

  @override
  Widget build(BuildContext context) {
    final String doctorId = FirebaseAuth.instance.currentUser?.uid ?? "";

    return Scaffold(
      backgroundColor: doctorBg,
      appBar: AppBar(
        title: const Text("حسابي المهني",
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
        centerTitle: true,
        backgroundColor: doctorPrimary,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_rounded, color: Colors.white),
            onPressed: () async {
              await FirebaseAuth.instance.signOut();
              if (context.mounted) {
                Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
              }
            },
          ),
        ],
      ),
      body: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance.collection('Doctors').doc(doctorId).snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator(color: doctorPrimary));
          }
          if (!snapshot.hasData || !snapshot.data!.exists) {
            return const Center(child: Text("خطأ في تحميل البيانات"));
          }

          var data = snapshot.data!.data() as Map<String, dynamic>;
          double rating = (data['rating'] ?? 0.0).toDouble();
          bool isActive = data['isActive'] ?? false;

          return SingleChildScrollView(
            child: Column(
              children: [
                _buildHeader(data, rating, isActive),

                // تنبيه الحالة إذا كان الحساب غير مفعل
                if (!isActive) _buildInactiveWarning(),

                const SizedBox(height: 10),
                _buildInfoSection(data),

                Padding(
                  padding: const EdgeInsets.all(20),
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 55),
                      backgroundColor: doctorSecondary,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                      elevation: 0,
                    ),
                    onPressed: () {
                      final nameCtrl = TextEditingController(text: data['Name'] ?? "");
                      final phoneCtrl = TextEditingController(text: data['Phone'] ?? "");
                      final sectionCtrl = TextEditingController(text: data['Section'] ?? "");
                      final certsCtrl = TextEditingController(text: data['Certificates'] ?? "");

                      _showEditDoctorDialog(context, doctorId, nameCtrl, phoneCtrl, sectionCtrl, certsCtrl);
                    },
                    icon: const Icon(Icons.edit_note_rounded, color: Colors.white),
                    label: const Text("تعديل الملف المهني", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeader(Map<String, dynamic> data, double rating, bool isActive) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.only(bottom: 30, top: 20, left: 20, right: 20),
      decoration: BoxDecoration(
        color: doctorPrimary,
        borderRadius: const BorderRadius.only(bottomLeft: Radius.circular(40), bottomRight: Radius.circular(40)),
      ),
      child: Column(
        children: [
          Stack(
            alignment: Alignment.bottomRight,
            children: [
              CircleAvatar(
                radius: 55,
                backgroundColor: Colors.white.withOpacity(0.1),
                child: const Icon(Icons.medical_services_rounded, size: 55, color: Colors.white),
              ),
              Container(
                padding: const EdgeInsets.all(4),
                decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                child: Icon(
                  isActive ? Icons.check_circle : Icons.pause_circle_filled,
                  color: isActive ? Colors.green : Colors.orange,
                  size: 28,
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          Text("د. ${data['Name'] ?? 'طبيب'}",
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white)),
          const SizedBox(height: 5),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              RatingBarIndicator(
                rating: rating,
                itemBuilder: (ctx, _) => const Icon(Icons.star_rounded, color: Colors.amber),
                itemCount: 5,
                itemSize: 20,
              ),
              const SizedBox(width: 8),
              Text(rating.toStringAsFixed(1), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ],
          ),
          Text("(${data['rating_count'] ?? 0} أستشارة مقيمة)",
              style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 12)),
        ],
      ),
    );
  }

  Widget _buildInactiveWarning() {
    return Container(
      margin: const EdgeInsets.all(20),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.orange.withOpacity(0.1),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.orange.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          const Icon(Icons.info_outline_rounded, color: Colors.orange),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              "حسابك حالياً غير مفعل. لن تتمكن من استقبال استشارات جديدة حتى تتم مراجعة بياناتك من قبل الإدارة.",
              style: TextStyle(fontSize: 12, color: Colors.deepOrangeAccent, fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoSection(Map<String, dynamic> data) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: [
          _buildDetailCard("البريد الإلكتروني", data['Email'] ?? "لا يوجد", Icons.email_outlined),
          _buildDetailCard("التخصص / القسم", data['Section'] ?? "غير محدد", Icons.local_hospital_outlined),
          _buildDetailCard("رقم التواصل", data['Phone'] ?? "لا يوجد", Icons.phone_android_rounded),
          _buildDetailCard("الشهادات والخبرات", data['Certificates'] ?? "لا توجد شهادات مسجلة", Icons.history_edu_rounded),
        ],
      ),
    );
  }

  Widget _buildDetailCard(String title, String value, IconData icon) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: doctorBg, borderRadius: BorderRadius.circular(12)),
            child: Icon(icon, color: doctorPrimary, size: 22),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: TextStyle(color: doctorSecondary, fontSize: 11, fontWeight: FontWeight.w500)),
                const SizedBox(height: 2),
                Text(value, style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: doctorPrimary)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showEditDoctorDialog(BuildContext context, String uid, TextEditingController nameCtrl, TextEditingController phoneCtrl, TextEditingController sectionCtrl, TextEditingController certsCtrl) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
        title: Text("تعديل البيانات المهنية", style: TextStyle(color: doctorPrimary, fontWeight: FontWeight.bold)),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildEditField(nameCtrl, "الاسم الكامل", Icons.person_outline),
              _buildEditField(phoneCtrl, "رقم الهاتف", Icons.phone_android_outlined, isNumber: true),
              _buildEditField(sectionCtrl, "التخصص / القسم", Icons.category_outlined),
              _buildEditField(certsCtrl, "الشهادات والخبرات", Icons.history_edu_rounded, maxLines: 3),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text("إلغاء", style: TextStyle(color: doctorSecondary))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: doctorPrimary, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
            onPressed: () async {
              try {
                await LoginRepository().updateDoctorProfile(uid: uid, name: nameCtrl.text, phone: phoneCtrl.text, section: sectionCtrl.text, certificates: certsCtrl.text);
                if (context.mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("تم تحديث ملفك المهني بنجاح")));
                }
              } catch (e) {
                if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("خطأ: $e")));
              }
            },
            child: const Text("حفظ", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Widget _buildEditField(TextEditingController ctrl, String label, IconData icon, {bool isNumber = false, int maxLines = 1}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: TextField(
        controller: ctrl,
        maxLines: maxLines,
        keyboardType: isNumber ? TextInputType.number : TextInputType.text,
        decoration: InputDecoration(
          labelText: label,
          labelStyle: TextStyle(color: doctorSecondary, fontSize: 13),
          prefixIcon: Icon(icon, color: doctorPrimary, size: 20),
          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide(color: doctorPrimary)),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
        ),
      ),
    );
  }
}