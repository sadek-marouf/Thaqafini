import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../logic/user/baby_bloc.dart';
import 'AddBabyScreen.dart';
import 'BabyProfileScreen.dart';

class ChildrenListScreen extends StatefulWidget {
  const ChildrenListScreen({super.key});

  @override
  State<ChildrenListScreen> createState() => _ChildrenListScreenState();
}

class _ChildrenListScreenState extends State<ChildrenListScreen> {
  // الهوية اللونية المعتمدة
  final Color primaryColor = const Color(0xFFC08261); // الوردي المترب
  final Color babyBlue = const Color(0xFF89CFF0);    // أزرق سماوي
  final Color babyPink = const Color(0xFFF4C2C2);    // وردي ناعم

  bool isGuest = false; // التحقق من حالة الضيف

  @override
  void initState() {
    super.initState();
    _checkUserStatus();
    context.read<BabyBloc>().add(WatchBabiesEvent());
  }

  // دالة التأكد من نوع الحساب (ضيف أم مستخدم مسجل)
  Future<void> _checkUserStatus() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      try {
        final doc = await FirebaseFirestore.instance
            .collection('PregnantWomen')
            .doc(user.uid)
            .get();
        if (mounted) {
          setState(() {
            isGuest = doc.data()?['isGuest'] ?? false;
          });
        }
      } catch (e) {
        debugPrint("Error fetching user status: $e");
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDFCF7), // الخلفية الموحدة
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        title: Text(
          "أطفالي",
          style: TextStyle(color: primaryColor, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        actions: [
          Padding(
            padding: const EdgeInsets.only(left: 8.0),
            child: IconButton(
              icon: Icon(
                  isGuest ? Icons.lock_outline_rounded : Icons.add_circle_outline,
                  color: isGuest ? Colors.grey : primaryColor,
                  size: 28
              ),
              onPressed: () {
                if (isGuest) {
                  _showGuestRestrictionAlert(context);
                } else {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const AddBabyScreen()),
                  );
                }
              },
            ),
          )
        ],
      ),
      body: BlocBuilder<BabyBloc, BabyState>(
        builder: (context, state) {
          if (state is BabyLoading) {
            return Center(child: CircularProgressIndicator(color: primaryColor));
          }

          if (state is BabiesLoaded) {
            if (state.babies.isEmpty) {
              return _buildEmptyState();
            }

            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: state.babies.length,
              itemBuilder: (context, index) {
                final baby = state.babies[index];
                final bool isMale = baby.gender == 'male';

                return Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.03),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      )
                    ],
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    leading: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: (isMale ? babyBlue : babyPink).withOpacity(0.15),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        isMale ? Icons.boy_rounded : Icons.girl_rounded,
                        color: isMale ? babyBlue : babyPink,
                        size: 30,
                      ),
                    ),
                    title: Text(
                      baby.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                        color: Colors.black87,
                      ),
                    ),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 4.0),
                      child: Text(
                        "تاريخ الميلاد: ${baby.birthDate.toLocal().toString().split(' ')[0]}",
                        style: TextStyle(color: Colors.grey[600]),
                      ),
                    ),
                    trailing: Icon(Icons.arrow_forward_ios, size: 16, color: primaryColor.withOpacity(0.5)),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => BabyProfileScreen(babyId: baby.id),
                        ),
                      );
                    },
                  ),
                );
              },
            );
          }

          if (state is BabyError) {
            return Center(
              child: Text(state.error, style: const TextStyle(color: Colors.red)),
            );
          }

          return const SizedBox();
        },
      ),
    );
  }

  // حالة الصفحة الفارغة مع رسالة مخصصة للضيف
  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
                isGuest ? Icons.child_care_rounded : Icons.child_friendly_outlined,
                size: 80,
                color: primaryColor.withOpacity(0.2)
            ),
            const SizedBox(height: 16),
            Text(
              isGuest
                  ? "عزيزتي الأم، يمكنك إضافة أطفالك ومتابعة جداول تطعيماتهم ونموهم بعد إتمام عملية التسجيل."
                  : "لم يتم إضافة أطفال بعد",
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey[500], fontSize: 15, height: 1.5),
            ),
          ],
        ),
      ),
    );
  }

  // تنبيه الضيف عند محاولة إضافة طفل
  void _showGuestRestrictionAlert(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text("متابعة صحة الطفل"),
        content: const Text("ميزات تتبع نمو الأطفال وجداول التطعيمات تتطلب حساباً مسجلاً لربط البيانات الطبية بشكل صحيح وتلقي التنبيهات."),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("لاحقاً", style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryColor,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: () => Navigator.pop(context),
            child: const Text("تسجيل الآن", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}