import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:thaqafni/repositories/login_repo.dart';
import 'package:intl/intl.dart';

class ProfileView extends StatelessWidget {
  const ProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    final LoginRepository _repo = LoginRepository();
    final user = FirebaseAuth.instance.currentUser;

    final Color primaryColor = const Color(0xFFC08261);
    final Color scaffoldBg = const Color(0xFFFDFCF7);

    return Scaffold(
      backgroundColor: scaffoldBg,
      appBar: AppBar(
        title: Text(
          "الملف الشخصي",
          style: TextStyle(color: primaryColor, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
      ),
      body: StreamBuilder<DocumentSnapshot>(
        stream: _repo.getUserStream(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator(color: primaryColor));
          }
          if (!snapshot.hasData || snapshot.data == null) {
            return const Center(child: Text("تعذر جلب البيانات"));
          }

          var userData = snapshot.data!.data() as Map<String, dynamic>;
          String uid = snapshot.data!.id;

          return SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              children: [
                const SizedBox(height: 30),

                // قسم الصورة والمعلومات الأساسية
                _buildHeader(userData, user, primaryColor),

                const SizedBox(height: 40),

                // خيارات الملف الشخصي
                _buildProfileOption(
                  icon: Icons.edit_note_rounded,
                  title: "تعديل البيانات الشخصية",
                  primaryColor: primaryColor,
                  onTap: () {
                    final nameController = TextEditingController(text: userData["Name"]);
                    final phoneController = TextEditingController(text: userData["Phone"]);
                    final ageController = TextEditingController(text: userData["Age"].toString());
                    DateTime selectData = userData["LMP"] != null
                        ? (userData["LMP"] as Timestamp).toDate()
                        : DateTime.now(); // تاريخ اليوم كافتراضي للضيف
                    _showEditDialog(context, nameController, phoneController, ageController, selectData, primaryColor);
                  },
                ),

                _buildProfileOption(
                  icon: Icons.notifications_active_outlined,
                  title: "إعدادات التنبيهات",
                  primaryColor: primaryColor,
                  onTap: () => _showNotificationSettings(context, userData, uid, primaryColor),
                ),



                _buildProfileOption(
                  icon: Icons.support_agent_rounded,
                  title: "مركز المساعدة",
                  primaryColor: primaryColor,
                  onTap: () {},
                ),

                const SizedBox(height: 30),

                // تسجيل الخروج
                _buildProfileOption(
                  icon: Icons.logout_rounded,
                  title: "تسجيل الخروج",
                  primaryColor: Colors.redAccent,
                  color: Colors.redAccent,
                  onTap: () async {
                    await FirebaseAuth.instance.signOut();
                    Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
                  },
                ),
                const SizedBox(height: 20),
              ],
            ),
          );
        },
      ),
    );
  }

  // 1. دالة الهيدر (الصورة والاسم)
  Widget _buildHeader(Map<String, dynamic> userData, User? user, Color primaryColor) {
    return Center(
      child: Column(
        children: [
          // الصورة الشخصية مع شارة القفل في حال كان ضيفاً
          Stack(
            alignment: Alignment.bottomRight,
            children: [
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: primaryColor.withOpacity(0.2), width: 2),
                ),
                child: CircleAvatar(
                  radius: 55,
                  backgroundColor: primaryColor.withOpacity(0.1),
                  child: Icon(Icons.person_rounded, size: 60, color: primaryColor),
                ),
              ),
              // إذا كان ضيفاً، نظهر أيقونة القفل الصغيرة أسفل الصورة
              if (userData['isGuest'] ?? false)
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.lock_person_rounded, color: primaryColor, size: 22),
                ),
            ],
          ),

          const SizedBox(height: 15),

          // عرض الاسم مع شارة "حساب ضيف" إذا لزم الأمر
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                userData['Name'] ?? "بدون اسم",
                style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87
                ),
              ),
            ],
          ),

          const SizedBox(height: 8),

          // الحاوية الخاصة بالبريد الإلكتروني ونوع الحساب
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            decoration: BoxDecoration(
              color: (userData['isGuest'] ?? false)
                  ? primaryColor.withOpacity(0.1) // لون خفيف للضيف
                  : Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                  color: (userData['isGuest'] ?? false)
                      ? primaryColor.withOpacity(0.3)
                      : Colors.transparent
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (userData['isGuest'] ?? false) ...[
                  Icon(Icons.stars_rounded, size: 14, color: primaryColor),
                  const SizedBox(width: 6),
                ],
                Text(
                  (userData['isGuest'] ?? false)
                      ? "حساب ضيف (غير مكتمل)"
                      : userData['Email'] ?? user?.email ?? "",
                  style: TextStyle(
                    color: (userData['isGuest'] ?? false) ? primaryColor : Colors.grey[600],
                    fontSize: 13,
                    fontWeight: (userData['isGuest'] ?? false) ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // 2. دالة خيارات القائمة
  Widget _buildProfileOption({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    required Color primaryColor,
    Color color = Colors.black87,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
          child: Icon(icon, color: color, size: 22),
        ),
        title: Text(title, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 15)),
        trailing: Icon(Icons.arrow_forward_ios_rounded, size: 16, color: Colors.grey[300]),
        onTap: onTap,
      ),
    );
  }

  // 3. نافذة تعديل البيانات (Dialog)
  void _showEditDialog(BuildContext context, TextEditingController nameCtrl,
      TextEditingController phoneCtrl, TextEditingController ageCtrl, DateTime lmpDate, Color pColor) {
    DateTime tempDate = lmpDate;
    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
          title: Text("تعديل البيانات", textAlign: TextAlign.center, style: TextStyle(color: pColor, fontWeight: FontWeight.bold)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildDialogField(nameCtrl, "الاسم الكامل", Icons.person_outline, pColor),
                _buildDialogField(phoneCtrl, "رقم الهاتف", Icons.phone_android_outlined, pColor),
                _buildDialogField(ageCtrl, "العمر", Icons.cake_outlined, pColor, isNumber: true),
                const SizedBox(height: 15),
                InkWell(
                  onTap: () async {
                    DateTime? picked = await showDatePicker(
                      context: context,
                      initialDate: tempDate,
                      firstDate: DateTime(2024),
                      lastDate: DateTime.now(),
                    );
                    if (picked != null) setDialogState(() => tempDate = picked);
                  },
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade200), borderRadius: BorderRadius.circular(15)),
                    child: Row(
                      children: [
                        Icon(Icons.calendar_month_outlined, color: pColor, size: 20),
                        const SizedBox(width: 10),
                        Expanded(child: Text("تاريخ LMP: ${DateFormat('yyyy-MM-dd').format(tempDate)}", style: const TextStyle(fontSize: 13))),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: Text("إلغاء")),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: pColor, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
              onPressed: () async {
                await LoginRepository().UpdateProfile(
                  uid: FirebaseAuth.instance.currentUser!.uid,
                  name: nameCtrl.text,
                  phone: phoneCtrl.text,
                  age: int.parse(ageCtrl.text),
                  lmp: tempDate,
                );
                Navigator.pop(context);
              },
              child: const Text("حفظ", style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  // 4. نافذة إعدادات التنبيهات (BottomSheet)
  void _showNotificationSettings(BuildContext context, Map<String, dynamic> data, String uid, Color pColor) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(25))),
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Padding(
          padding: const EdgeInsets.all(25.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text("إدارة التنبيهات", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 20),
              SwitchListTile(
                title: const Text("تنبيهات الاستشارات"),
                subtitle: const Text("عند الرد على استفساراتك"),
                value: data['consultationNotify'] ?? true,
                activeColor: pColor,
                onChanged: (val) async {
                  setModalState(() => data['consultationNotify'] = val);
                  await LoginRepository().updateNotificationSetting(uid, 'consultationNotify', val);
                },
              ),
              SwitchListTile(
                title: const Text("تنبيهات التطعيمات"),
                subtitle: const Text("تذكير بمواعيد لقاحات الطفل"),
                value: data['vaccinationNotify'] ?? true,
                activeColor: pColor,
                onChanged: (val) async {
                  setModalState(() => data['vaccinationNotify'] = val);
                  await LoginRepository().updateNotificationSetting(uid, 'vaccinationNotify', val);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  // 5. حقل الإدخال في الديالوج
  Widget _buildDialogField(TextEditingController ctrl, String label, IconData icon, Color pColor, {bool isNumber = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: TextField(
        controller: ctrl,
        keyboardType: isNumber ? TextInputType.number : TextInputType.text,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, size: 20, color: pColor),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
        ),
      ),
    );
  }
}