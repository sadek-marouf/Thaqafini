import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

import '../../logic/user/advice_bloc.dart';
import '../../models/Nutrition Model.dart';

class NutritionTab extends StatelessWidget {
  final List<NutritionModel> plans;
  final String status;
  final NutritionModel? analyzedMeal;
  final bool isAnalyzing;
  final String? healthGuidance;
  final Map<String, dynamic>? activePlan;

  const NutritionTab({
    super.key,
    required this.plans,
    required this.status,
    required this.isAnalyzing,
    this.analyzedMeal,
    this.healthGuidance,
    this.activePlan,
  });

  @override
  Widget build(BuildContext context) {
    // حسابات السعرات (افتراضياً 0 للوجبة الحالية حتى يتم تحليلها)
    final int targetCals = activePlan?['daily_calories'] ?? 2000;
    final int consumedCals = int.tryParse(analyzedMeal?.calories.toString() ?? '0') ?? 0;
    final double progress = (consumedCals / targetCals).clamp(0.0, 1.0);

    return Stack(
      children: [
        ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _buildHealthStatusRow(),
            const SizedBox(height: 16),

            // لوحة التحكم بالسعرات (Dashboard)
            _buildCalorieDashboard(targetCals, consumedCals, progress),

            const SizedBox(height: 20),
            if (activePlan != null) _buildTrimesterInfoCard(),

            const SizedBox(height: 20),
            _buildScannerSection(context),

            const SizedBox(height: 24),
            _buildSectionTitle("اقتراحات غذائية عامة", Icons.restaurant_menu),
            const SizedBox(height: 12),
            ...plans.map(_buildExpandableFoodCard),
          ],
        ),
        if (isAnalyzing) _buildLoadingOverlay(),
      ],
    );
  }

  /// 1. لوحة تحكم السعرات التفاعلية
  Widget _buildCalorieDashboard(int target, int consumed, double progress) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 15, offset: const Offset(0, 5))],
      ),
      child: Row(
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: 80,
                height: 80,
                child: CircularProgressIndicator(
                  value: progress,
                  strokeWidth: 8,
                  backgroundColor: Colors.grey.shade100,
                  valueColor: AlwaysStoppedAnimation<Color>(progress > 0.8 ? Colors.orange : Colors.green),
                ),
              ),
              Text("${(progress * 100).toInt()}%", style: const TextStyle(fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("ميزانية السعرات اليومية", style: TextStyle(color: Colors.grey, fontSize: 13)),
                const SizedBox(height: 4),
                Text("$consumed / $target سعرة", style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Text(
                  consumed >= target ? "وصلتِ للحد اليومي" : "المتبقي لكِ: ${target - consumed} سعرة",
                  style: TextStyle(color: consumed >= target ? Colors.red : Colors.green, fontWeight: FontWeight.w600, fontSize: 12),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }

  /// 2. كارت معلومات المرحلة (Trimester)
  Widget _buildTrimesterInfoCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [Colors.blue.shade800, Colors.blue.shade600]),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(activePlan!['title_ar'], style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 4),
          Text("الهدف: ${activePlan!['focus_nutrient']}", style: const TextStyle(color: Colors.white70, fontSize: 12)),
        ],
      ),
    );
  }

  Widget _buildHealthStatusRow() {
    return Row(
      children: [
        const Icon(Icons.shield, color: Colors.blue, size: 20),
        const SizedBox(width: 8),
        Text("حالة الفحص: ", style: TextStyle(color: Colors.grey.shade600)),
        Text(status, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.blue)),
      ],
    );
  }

  Widget _buildScannerSection(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [Colors.green.shade700, Colors.green.shade500]),
        borderRadius: BorderRadius.circular(24),
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          const Text("ماسح الوجبات الذكي", style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 15),
          Row(
            children: [
              Expanded(child: _buildSourceButton(context, Icons.camera_alt, "كاميرا", ImageSource.camera)),
              const SizedBox(width: 10),
              Expanded(child: _buildSourceButton(context, Icons.photo_library, "استوديو", ImageSource.gallery)),
            ],
          ),
          if (analyzedMeal != null) ...[
            const SizedBox(height: 16),
            _buildAnalysisResultCard(analyzedMeal!),
          ]
        ],
      ),
    );
  }

  Widget _buildAnalysisResultCard(NutritionModel meal) {
    // تحديد ما إذا كان هناك تحذير بناءً على النصيحة الطبية
    bool isWarning = healthGuidance?.contains("⚠️") ?? false;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: isWarning ? Colors.red.withOpacity(0.1) : Colors.black.withOpacity(0.05),
            blurRadius: 10,
            spreadRadius: 2,
          )
        ],
        border: Border.all(
          color: isWarning ? Colors.red.shade200 : Colors.green.shade200,
          width: 1.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // رأس الكارت: الاسم والحالة العامة
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  meal.titleAr,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.black87),
                ),
              ),
              _buildBadge(
                isWarning ? "تحذير طبي" : "آمن لكِ",
                isWarning ? Colors.red : Colors.green,
              ),
            ],
          ),
          const SizedBox(height: 12),

          // النصيحة المخصصة (الذكاء الاصطناعي المربوط بالفحص)
          if (healthGuidance != null)
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isWarning ? Colors.red.shade50 : Colors.green.shade50,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                healthGuidance!,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: isWarning ? Colors.red.shade900 : Colors.green.shade900,
                ),
              ),
            ),

          const SizedBox(height: 16),

          // شبكة العناصر الغذائية (Nutrients Grid)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _nutrientItem("السعرات", "${meal.calories}", Icons.local_fire_department, Colors.orange),
              _nutrientItem("البروتين", meal.protein, Icons.fitness_center, Colors.blue),
              _nutrientItem("السكر", meal.sugarLevel, Icons.opacity, _getLevelColor(meal.sugarLevel)),
              _nutrientItem("الملح", meal.saltLevel, Icons.science, _getLevelColor(meal.saltLevel)),
            ],
          ),

          const Divider(height: 30),

          // العلامات الصحية التلقائية
          Row(
            children: [
              _healthTag("آمن للسكري", meal.isSafeForDiabetes),
              const SizedBox(width: 8),
              _healthTag("آمن للضغط", meal.isSafeForHypertension),
            ],
          ),
        ],
      ),
    );
  }
  // دالة مساعدة لتحويل مستويات السكر والملح إلى ألوان
  Color _getLevelColor(String level) {
    switch (level.toLowerCase()) {
      case 'high':
        return Colors.red.shade700;
      case 'medium':
        return Colors.orange.shade700;
      case 'low':
        return Colors.green.shade700;
      default:
        return Colors.grey;
    }
  }
  // أداة لعرض عنصر غذائي واحد بشكل جميل
  Widget _nutrientItem(String label, String value, IconData icon, Color color) {
    return Column(
      children: [
        Icon(icon, size: 20, color: color),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(fontSize: 10, color: Colors.grey)),
        Text(
          value,
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: color),
        ),
      ],
    );
  }

  // أداة لعرض الوسوم الصحية (Safe/Unsafe)
  Widget _healthTag(String title, bool isSafe) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: isSafe ? Colors.green.shade50 : Colors.red.shade50,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: isSafe ? Colors.green.shade200 : Colors.red.shade200),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(isSafe ? Icons.check_circle : Icons.cancel, size: 14, color: isSafe ? Colors.green : Colors.red),
          const SizedBox(width: 4),
          Text(
            title,
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: isSafe ? Colors.green.shade800 : Colors.red.shade800),
          ),
        ],
      ),
    );
  }
  /// أدوات مساعدة للعناصر المتكررة
  Widget _buildSectionTitle(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: Colors.blueGrey, size: 20),
        const SizedBox(width: 8),
        Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _buildSourceButton(BuildContext context, IconData icon, String label, ImageSource source) {
    return ElevatedButton.icon(
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.white,
        foregroundColor: Colors.green.shade800,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      icon: Icon(icon, size: 18),
      label: Text(label),
      onPressed: () async {
        final picker = ImagePicker();
        final image = await picker.pickImage(source: source);
        if (image != null && context.mounted) {
          context.read<AdviceBloc>().add(OnAnalyzeMealImage(image.path));
        }
      },
    );
  }

  Widget _buildExpandableFoodCard(NutritionModel plan) {
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: Colors.grey.shade100)),
      child: ExpansionTile(
        title: Text(plan.titleAr, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
        leading: const Icon(Icons.circle, size: 12, color: Colors.green),
        children: [Padding(padding: const EdgeInsets.all(16), child: Text(plan.medicalAdvice, style: const TextStyle(fontSize: 13)))],
      ),
    );
  }

  Widget _buildLoadingOverlay() {
    return Container(
      color: Colors.black26,
      child: const Center(child: CircularProgressIndicator(color: Colors.white)),
    );
  }

  Widget _buildBadge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(8)),
      child: Text(text, style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
    );
  }
}