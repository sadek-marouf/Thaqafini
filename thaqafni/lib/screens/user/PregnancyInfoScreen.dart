import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../logic/Admin/pregnancy_bloc.dart';
import '../../models/PregnancyLevelModel.dart';

class PregnancyInfoScreen extends StatefulWidget {
  final int currentWeek; // الأسبوع الفعلي للحامل من الحسابات

  const PregnancyInfoScreen({super.key, required this.currentWeek});

  @override
  State<PregnancyInfoScreen> createState() => _PregnancyInfoScreenState();
}

class _PregnancyInfoScreenState extends State<PregnancyInfoScreen> {
  final Color primaryColor = const Color(0xFFC08261);
  final Color secondaryColor = const Color(0xFFE2C799);
  final Color scaffoldBg = const Color(0xFFFDFCF7);

  @override
  void initState() {
    super.initState();
    // جلب البيانات عند فتح الصفحة
    context.read<PregnancyBloc>().add(FetchPregnancyLevels());
  }

  // دالة ذكية لإيجاد أقرب أسبوع مسجل (Range Logic)
  int _getTargetWeek(List<PregnancyLevelModel> levels) {
    if (levels.isEmpty) return -1;


    final availableWeeks = levels.where((l) => l.week <= widget.currentWeek).toList();

    if (availableWeeks.isNotEmpty) {
      return availableWeeks.last.week; // آخر عنصر هو الأقرب (مثلاً 6)
    } else {
      return levels.first.week; // إذا كانت في أسبوع أقل من أول نطاق (مثلاً الأسبوع 2)
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: scaffoldBg,
      appBar: AppBar(
        title: const Text("رحلة التطور الأسبوعية",
            style: TextStyle(color: Colors.brown, fontWeight: FontWeight.bold, fontSize: 18)),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0.5,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.brown, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: BlocBuilder<PregnancyBloc, PregnancyState>(
        builder: (context, state) {
          if (state is PregnancyLoading) {
            return Center(child: CircularProgressIndicator(color: primaryColor));
          }

          if (state is PregnancyLoaded) {
            final levels = state.levels;
            // تحديد الأسبوع المستهدف للعرض المميز
            int targetWeek = _getTargetWeek(levels);

            return ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
              itemCount: levels.length,
              itemBuilder: (context, index) {
                final weekData = levels[index];
                bool isHighlighted = weekData.week == targetWeek;

                if (isHighlighted) {
                  return _buildCurrentWeekSpecialCard(weekData);
                } else {
                  return _buildRegularWeekCard(weekData);
                }
              },
            );
          }
          return const Center(child: Text("لا توجد بيانات متاحة حالياً"));
        },
      ),
    );
  }

  // 1. التصميم المميز (لأقرب أسبوع لحالة الحامل)
  Widget _buildCurrentWeekSpecialCard(PregnancyLevelModel data) {
    return Container(
      margin: const EdgeInsets.only(bottom: 25),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(color: primaryColor.withOpacity(0.15), blurRadius: 25, offset: const Offset(0, 10))
        ],
      ),
      child: Column(
        children: [
          // الجزء العلوي الملون
          Container(
            padding: const EdgeInsets.all(25),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [secondaryColor, primaryColor],
                begin: Alignment.topLeft, end: Alignment.bottomRight,
              ),
              borderRadius: const BorderRadius.only(topLeft: Radius.circular(30), topRight: Radius.circular(30)),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), shape: BoxShape.circle),
                  child: Text("${data.week}",
                      style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("أنتِ في الأسبوع ${widget.currentWeek}",
                          style: const TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.bold)),
                      Text(data.title,
                          style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // محتوى المعلومات
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                _infoTile(Icons.straighten, "حجم الجنين", data.babySize, Colors.blueGrey),
                const SizedBox(height: 15),
                _infoTile(Icons.child_care, "تطورات الجنين", data.description, primaryColor),
                const SizedBox(height: 15),
                _infoTile(Icons.favorite_border, "تغيرات جسمكِ", data.motherChanges, const Color(0xFF8D6E63)),
                const Divider(height: 30),

                // صندوق النصيحة الذهبي
                Container(
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: Colors.amber.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(color: Colors.amber.withOpacity(0.2)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.tips_and_updates_outlined, color: Colors.orange),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(data.tips,
                            style: const TextStyle(fontSize: 13, height: 1.5, color: Colors.brown, fontStyle: FontStyle.italic)),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoTile(IconData icon, String title, String content, Color color) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: color),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: color)),
              const SizedBox(height: 4),
              Text(content, style: const TextStyle(fontSize: 14, color: Colors.black87, height: 1.5)),
            ],
          ),
        ),
      ],
    );
  }

  // 2. التصميم العادي (لباقي محطات الحمل)
  Widget _buildRegularWeekCard(PregnancyLevelModel data) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: ExpansionTile(
        tilePadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        leading: Text("${data.week}",
            style: TextStyle(color: primaryColor.withOpacity(0.5), fontSize: 20, fontWeight: FontWeight.bold)),
        title: Text("الأسبوع ${data.week}",
            style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.brown)),
        subtitle: Text(data.title, style: const TextStyle(fontSize: 12)),
        childrenPadding: const EdgeInsets.all(20),
        children: [
          Text(data.description, style: const TextStyle(fontSize: 13, height: 1.5, color: Colors.black54)),
          const SizedBox(height: 10),
          Align(
            alignment: Alignment.centerLeft,
            child: Text("حجم الجنين: ${data.babySize}",
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.blueGrey)),
          ),
        ],
      ),
    );
  }
}