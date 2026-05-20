import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../logic/user/advice_bloc.dart';
import '../../repositories/care_repo.dart';
import 'exercise_tab.dart';
import 'nutrition_tab.dart';

class AdviceView extends StatefulWidget {
  const AdviceView({super.key});

  @override
  State<AdviceView> createState() => _AdviceViewState();
}

class _AdviceViewState extends State<AdviceView> {
  // حالة الضيف والمعرف الخاص بالمستخدم
  bool isGuest = false;
  final String uid = FirebaseAuth.instance.currentUser?.uid ?? "";

  // الألوان المعتمدة للهوية الجديدة
  final Color primaryColor = const Color(0xFFC08261); // الوردي المترب
  final Color sageGreen = const Color(0xFF8A9A5B);   // الأخضر المريمي للرعاية

  @override
  void initState() {
    super.initState();
    _checkGuestStatus();
  }

  // دالة التحقق من حالة المستخدم (ضيف أم مستخدم مسجل)
  Future<void> _checkGuestStatus() async {
    try {
      final doc = await FirebaseFirestore.instance
          .collection('PregnantWomen')
          .doc(uid)
          .get();

      if (doc.exists) {
        if (mounted) {
          setState(() {
            isGuest = doc.data()?['isGuest'] ?? false;
          });
        }
      }
    } catch (e) {
      debugPrint("Error checking guest status: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => AdviceBloc(CareRepository())..add(OnLoadAdvice()),
      child: DefaultTabController(
        length: 2,
        child: Scaffold(
          backgroundColor: const Color(0xFFFDFCF7), // الخلفية البيج الفاتحة الموحدة
          appBar: AppBar(
            elevation: 0,
            backgroundColor: Colors.white,
            centerTitle: true,
            title: Text(
              "الإرشادات الذكية",
              style: TextStyle(
                color: primaryColor,
                fontWeight: FontWeight.bold,
                fontSize: 20,
              ),
            ),
            bottom: TabBar(
              indicatorColor: sageGreen,
              indicatorWeight: 3,
              labelColor: sageGreen,
              unselectedLabelColor: Colors.grey[400],
              labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
              tabs: const [
                Tab(
                  text: "التغذية",
                  icon: Icon(Icons.restaurant_rounded),
                ),
                Tab(
                  text: "التمارين",
                  icon: Icon(Icons.fitness_center_rounded),
                ),
              ],
            ),
          ),
          body: BlocBuilder<AdviceBloc, AdviceState>(
            builder: (context, state) {
              if (state is AdviceLoading) {
                return Center(
                  child: CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(sageGreen),
                  ),
                );
              }

              if (state is AdviceLoaded) {
                return RefreshIndicator(
                  color: sageGreen,
                  onRefresh: () async {
                    context.read<AdviceBloc>().add(OnLoadAdvice());
                  },
                  child: TabBarView(
                    children: [
                      // قسم التغذية مع تمرير حالة الضيف لتقييد الميزات الذكية
                      NutritionTab(
                        isGuest: isGuest, // مررنا الحالة هنا
                        status: isGuest ? "ضيف" : state.status,
                        plans: state.nutritionPlans,
                        analyzedMeal: state.analyzedMeal,
                        isAnalyzing: state.isAnalyzing,
                        healthGuidance: state.healthGuidance,
                        activePlan: state.activePlan,
                        consumedCalories: state.consumedCalories,
                      ),
                      // قسم التمارين مع تمرير حالة الضيف
                      ExerciseTab(
                        isGuest: isGuest, // مررنا الحالة هنا
                        items: state.exercises,
                        status: isGuest ? "عام" : state.status,
                      ),
                    ],
                  ),
                );
              }

              if (state is AdviceError) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.error_outline, size: 50, color: primaryColor),
                      const SizedBox(height: 10),
                      Text(
                        state.message,
                        style: const TextStyle(color: Colors.redAccent),
                      ),
                      const SizedBox(height: 10),
                      TextButton.icon(
                        onPressed: () => context.read<AdviceBloc>().add(OnLoadAdvice()),
                        icon: const Icon(Icons.refresh),
                        label: Text("إعادة المحاولة", style: TextStyle(color: sageGreen)),
                      )
                    ],
                  ),
                );
              }

              return const SizedBox();
            },
          ),
        ),
      ),
    );
  }
}