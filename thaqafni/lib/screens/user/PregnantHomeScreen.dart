import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../../controller/PregnancyCalculator.dart';
import '../../repositories/health_repo.dart';
import '../../repositories/login_repo.dart';

import 'BabyProfileScreen.dart';
import 'ChildrenListScreen.dart';
import 'ConsultationListScreen.dart';
import 'HealthView.dart';
import 'PregnancyInfoScreen.dart';
import 'ProfileView.dart';
import 'advice_view.dart';

class PregnantHomeScreen extends StatefulWidget {
  const PregnantHomeScreen({super.key});

  @override
  State<PregnantHomeScreen> createState() => _PregnantHomeScreenState();
}

class _PregnantHomeScreenState extends State<PregnantHomeScreen> {
  int _selectedIndex = 0;

  // الألوان الموحدة للهوية البصرية
  final Color primaryColor = const Color(0xFFC08261);
  final Color secondaryColor = const Color(0xFFE2C799);

  final List<Widget> _pages = [
    const DashboardView(),
    const HealthView(),
    const AdviceView(),
    const ProfileView(),
    const ConsultationListScreen(),
    ChildrenListScreen()
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDFCF7), // خلفية هادئة جداً
      body: _pages[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) => setState(() => _selectedIndex = index),
        type: BottomNavigationBarType.fixed,
        selectedItemColor: primaryColor,
        unselectedItemColor: Colors.grey.shade400,
        backgroundColor: Colors.white,
        elevation: 10,
        showUnselectedLabels: true,
        selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_outlined), activeIcon: Icon(Icons.home), label: "الرئيسية"),
          BottomNavigationBarItem(icon: Icon(Icons.favorite_border), activeIcon: Icon(Icons.favorite), label: "صحتي"),
          BottomNavigationBarItem(icon: Icon(Icons.article_outlined), activeIcon: Icon(Icons.article), label: "ثقفني"),
          BottomNavigationBarItem(icon: Icon(Icons.person_outline), activeIcon: Icon(Icons.person), label: "حسابي"),
          BottomNavigationBarItem(icon: Icon(Icons.contact_support_outlined), activeIcon: Icon(Icons.contact_support), label: "استشارة"),
          BottomNavigationBarItem(icon: Icon(Icons.baby_changing_station_outlined), activeIcon: Icon(Icons.baby_changing_station), label: "الأطفال")
        ],
      ),
    );
  }
}

class DashboardView extends StatelessWidget {
  const DashboardView({super.key});

  // الألوان داخل الـ View
  final Color primaryColor = const Color(0xFFC08261);
  final Color secondaryColor = const Color(0xFFE2C799);

  @override
  Widget build(BuildContext context) {
    final LoginRepository repo = LoginRepository();

    return Scaffold(
      backgroundColor: const Color(0xFFFDFCF7),
      body: FutureBuilder<Map<String, dynamic>?>(
        future: repo.getCurrentUserData(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError || !snapshot.hasData || snapshot.data == null) {
            return const Center(child: Text("يرجى التأكد من إكمال بيانات الحمل"));
          }

          final userData = snapshot.data!;
          if (userData['LMP'] == null) {
            return const Center(child: Text("بيانات الحمل غير مكتملة"));
          }

          final DateTime lmpDate = (userData['LMP'] as Timestamp).toDate();
          final int week = PregnancyUtils.calculateCurrentWeek(lmpDate);
          final int days = PregnancyUtils.calculateExtraDays(lmpDate);
          final double progress = PregnancyUtils.calculateProgress(lmpDate);
          final DateTime dueDate = PregnancyUtils.calculateDueDate(lmpDate);

          return SingleChildScrollView(
            child: Column(
              children: [
                _buildProfessionalHeader(week),
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildMotivationCard(),
                      const SizedBox(height: 20),
                      _buildProgressCard(week, days, progress),
                      const SizedBox(height: 20),
                      _buildDueDateBanner(dueDate),
                      const SizedBox(height: 25),
                      const Text(
                        "اختصارات الرعاية",
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF5D4037)),
                      ),
                      const SizedBox(height: 15),
                      Row(
                        children: [
                          // زر الفحص الطبي
                          _buildActionBtn(context, Icons.assignment_outlined, "فحص طبي", primaryColor, () {
                            // أضف الوظيفة هنا لاحقاً
                            print("تم الضغط على الفحص الطبي");
                          }),

                          const SizedBox(width: 12),

                          // زر معلومات الحمل (الذي قمنا ببرمجته)
                          _buildActionBtn(context, Icons.info_outline, "معلومات الحمل", secondaryColor, () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => PregnancyInfoScreen(currentWeek: week),
                              ),
                            );
                          }),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildProfessionalHeader(int week) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.only(top: 60, left: 20, right: 20, bottom: 40),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [secondaryColor, primaryColor],
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
        ),
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(40),
          bottomRight: Radius.circular(40),
        ),
      ),
      child: Column(
        children: [
          const Text(
            "رحلة الأمومة",
            style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              "أنتِ الآن في الأسبوع $week",
              style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMotivationCard() {

    final HealthRepository healthRepo = HealthRepository();

    return FutureBuilder<String>(
      future: healthRepo.getRandomMotivationalAdvice(),
      builder: (context, snapshot) {

        String advice = "أنتِ تقومين بعمل رائع، اعتني بنفسك وبجنينك.";

        if (snapshot.hasData) {
          advice = snapshot.data!;
        }

        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: secondaryColor.withOpacity(0.3)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.02),
                blurRadius: 10,
                offset: const Offset(0, 4),
              )
            ],
          ),
          child: Row(
            children: [
              // أيقونة متحركة بسيطة تعطي حيوية للتصميم
              Icon(Icons.auto_awesome, color: secondaryColor, size: 30),
              const SizedBox(width: 12),
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 500),
                  child: Text(
                    advice,
                    key: ValueKey(advice), // لتفعيل حركة الانتقال عند تغيير النص
                    style: const TextStyle(
                      fontSize: 14,
                      fontStyle: FontStyle.italic,
                      color: Colors.brown,
                      height: 1.4,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
  //تقدم الحمل
  Widget _buildProgressCard(int week, int days, double progress) {
    return Card(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: Colors.grey.shade100),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Row(
          children: [
            Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  height: 80, width: 80,
                  child: CircularProgressIndicator(
                    value: progress,
                    strokeWidth: 10,
                    backgroundColor: secondaryColor.withOpacity(0.1),
                    color: primaryColor,
                  ),
                ),
                Text("${(progress * 100).toInt()}%",
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: primaryColor)),
              ],
            ),
            const SizedBox(width: 25),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("تقدم الحمل", style: TextStyle(color: Colors.grey.shade600, fontSize: 14)),
                  const SizedBox(height: 5),
                  Text("$week أسبوع و $days أيام",
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: primaryColor)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDueDateBanner(DateTime date) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: secondaryColor.withOpacity(0.15),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: secondaryColor.withOpacity(0.2)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.event_available, size: 22, color: primaryColor),
          const SizedBox(width: 12),
          Text(
            "موعد الولادة المرتقب: ${date.day}/${date.month}/${date.year}",
            style: TextStyle(color: primaryColor, fontWeight: FontWeight.bold, fontSize: 15),
          ),
        ],
      ),
    );
  }

  Widget _buildActionBtn(
      BuildContext context,
      IconData icon,
      String label,
      Color color,
      VoidCallback onTap
      ) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 25),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.grey.shade100),
            boxShadow: [
              BoxShadow(
                  color: Colors.black.withOpacity(0.02),
                  blurRadius: 10,
                  offset: const Offset(0, 5)
              )
            ],
          ),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    shape: BoxShape.circle
                ),
                child: Icon(icon, color: color, size: 28),
              ),
              const SizedBox(height: 12),
              Text(
                  label,
                  style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.brown)
              ),
            ],
          ),
        ),
      ),
    );
  }
}