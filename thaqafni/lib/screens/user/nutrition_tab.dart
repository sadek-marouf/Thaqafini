import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

import '../../logic/user/advice_bloc.dart';
import '../../models/DietaryPlanModel.dart';
import '../../models/Nutrition Model.dart';

class NutritionTab extends StatelessWidget {
  final List<NutritionModel> plans;
  final String status;
  final NutritionModel? analyzedMeal;
  final bool isAnalyzing;
  final String? healthGuidance;
  final DietaryPlanModel? activePlan;
  final int consumedCalories;
  final bool isGuest;
  final Color primaryColor = const Color(0xFFC08261); // وردي مترب
  final Color sageGreen = const Color(0xFF8A9A5B);   // أخضر مريمي

  const NutritionTab({
    super.key,
    required this.plans,
    required this.status,
    required this.isAnalyzing,
    this.analyzedMeal,
    this.healthGuidance,
    this.activePlan,
    required this.consumedCalories,
    this.isGuest = false,
  });

  @override
  Widget build(BuildContext context) {

    final int targetCals = isGuest ? 2000 : (activePlan?.dailyCalories ?? 2000);
    final int consumedCals = isGuest ? 0 : consumedCalories;
    final double progress = (targetCals > 0)
        ? (consumedCals / targetCals).clamp(0.0, 1.0)
        : 0.0;

    return Stack(
      children: [
        ListView(
          padding: const EdgeInsets.all(16),
          children: [

            _buildCalorieDashboard(targetCals, consumedCals, progress),

            const SizedBox(height: 20),

            if (activePlan != null && !isGuest)
              _buildTrimesterInfoCard()
            else if (isGuest)
              _buildGuestWelcomeCard(),

            const SizedBox(height: 20),

            // قسم الماسح الذكي (سيكون مقيداً للضيف)
            _buildScannerSection(context),

            const SizedBox(height: 24),
            _buildSectionTitle(isGuest ? "نصائح تغذية عامة" : "اقتراحات غذائية مخصصة لكِ", Icons.auto_awesome_outlined),
            const SizedBox(height: 12),

            // إذا كان ضيفاً، نعرض له أول خطة متاحة كعينة، وإلا نعرض خطته المخصصة
            if (activePlan != null)
              _buildExpandableFoodCard(activePlan!)
            else if (plans.isNotEmpty)
              _buildExpandableFoodCard(plans.first as DietaryPlanModel),
          ],
        ),
        if (isAnalyzing) _buildLoadingOverlay(),
      ],
    );
  }

  /// كارت ترحيبي للضيف يشرح له فوائد التسجيل
  Widget _buildGuestWelcomeCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: primaryColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: primaryColor.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Icon(Icons.auto_fix_high_rounded, color: primaryColor, size: 30),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("فعّلي ميزة التخصيص الذكي", style: TextStyle(color: primaryColor, fontWeight: FontWeight.bold, fontSize: 14)),
                const Text("أكملي ملفك الطبي لنقوم بحساب سعراتك الحرارية بدقة بناءً على شهر حملك وحالتك الصحية.", style: TextStyle(fontSize: 11, height: 1.4)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCalorieDashboard(int target, int consumed, double progress) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 15)],
      ),
      child: Opacity(
        opacity: isGuest ? 0.6 : 1.0, // جعلها باهتة قليلاً للضيف كإشارة للميزة المقيدة
        child: Row(
          children: [
            Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 85,
                  height: 85,
                  child: CircularProgressIndicator(
                    value: isGuest ? 0.1 : progress,
                    strokeWidth: 10,
                    backgroundColor: sageGreen.withOpacity(0.1),
                    valueColor: AlwaysStoppedAnimation<Color>(sageGreen),
                  ),
                ),
                Text(isGuest ? "؟" : "${(progress * 100).toInt()}%", style: TextStyle(fontWeight: FontWeight.bold, color: sageGreen, fontSize: 16)),
              ],
            ),
            const SizedBox(width: 25),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("استهلاك السعرات اليومي", style: TextStyle(color: Colors.grey[600], fontSize: 13)),
                  const SizedBox(height: 5),
                  Text(isGuest ? "--- / 2000" : "$consumed / $target", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: primaryColor)),
                  if (isGuest)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text("سجلي دخولك لتفعيل العداد", style: TextStyle(color: primaryColor, fontSize: 10, fontWeight: FontWeight.bold)),
                    ),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildScannerSection(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: sageGreen.withOpacity(0.08),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: sageGreen.withOpacity(0.1)),
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (isGuest) Icon(Icons.lock_outline, size: 18, color: sageGreen),
              const SizedBox(width: 8),
              Text("ماسح الوجبات بالذكاء الاصطناعي", style: TextStyle(color: sageGreen, fontSize: 17, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 15),
          Row(
            children: [
              Expanded(child: _buildSourceButton(context, Icons.camera_alt_rounded, "الكاميرا", ImageSource.camera)),
              const SizedBox(width: 12),
              Expanded(child: _buildSourceButton(context, Icons.image_rounded, "المعرض", ImageSource.gallery)),
            ],
          ),
          if (analyzedMeal != null && !isGuest) ...[
            const SizedBox(height: 20),
            _buildAnalysisResultCard(context, analyzedMeal!),
          ]
        ],
      ),
    );
  }

  Widget _buildSourceButton(BuildContext context, IconData icon, String label, ImageSource source) {
    return ElevatedButton.icon(
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.white,
        foregroundColor: isGuest ? Colors.grey : sageGreen,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15), side: BorderSide(color: isGuest ? Colors.grey.shade300 : sageGreen.withOpacity(0.2))),
        padding: const EdgeInsets.symmetric(vertical: 12),
      ),
      icon: Icon(icon, size: 20),
      label: Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
      onPressed: isGuest
          ? () => _showGuestDialog(context) // تنبيه الضيف عند المحاولة
          : () async {
        final picker = ImagePicker();
        final image = await picker.pickImage(source: source);
        if (image != null && context.mounted) {
          context.read<AdviceBloc>().add(OnAnalyzeMealImage(image.path));
        }
      },
    );
  }

  void _showGuestDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text("ميزة تحليل الوجبات"),
        content: const Text("هذه الميزة الذكية تتطلب معرفة تاريخك الصحي (مثل السكري أو الضغط) لتقديم إرشادات آمنة لكِ. يرجى إكمال ملفك الشخصي لتفعيلها."),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("لاحقاً")),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: sageGreen),
            onPressed: () => Navigator.pop(context),
            child: const Text("إكمال الملف", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  // ... باقي الدوال ( _buildTrimesterInfoCard, _buildAnalysisResultCard, _buildExpandableFoodCard, إلخ)
  // تظل كما هي في كودك الأصلي مع استبدال الألوان والمسميات حسب الحاجة ...

  Widget _buildTrimesterInfoCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [primaryColor, primaryColor.withOpacity(0.8)]),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          const Icon(Icons.info_outline, color: Colors.white, size: 30),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(activePlan!.titleAr, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                Text("التركيز الحالي: ${activePlan!.focusNutrient}", style: const TextStyle(color: Colors.white70, fontSize: 12)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: primaryColor, size: 22),
        const SizedBox(width: 8),
        Text(title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Colors.brown)),
      ],
    );
  }

  Widget _buildExpandableFoodCard(DietaryPlanModel plan) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10)],
      ),
      child: ExpansionTile(
        tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        childrenPadding: const EdgeInsets.all(16),
        leading: CircleAvatar(
          backgroundColor: sageGreen.withOpacity(0.1),
          child: Icon(Icons.restaurant, color: sageGreen),
        ),
        title: Text(plan.titleAr, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
        subtitle: Text("السعرات المقترحة: ${plan.dailyCalories}", style: TextStyle(fontSize: 12, color: Colors.grey[600])),
        children: [
          _sectionTitle("💡 الأهمية الطبية"),
          Text(plan.medicalImportance, style: const TextStyle(height: 1.6, fontSize: 13)),
          const SizedBox(height: 16),
          _sectionTitle("🥗 أطعمة مقترحة"),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: plan.recommendedFoods.map((e) => _chip(e, sageGreen)).toList(),
          ),
          const SizedBox(height: 16),
          _sectionTitle("🚫 يجب تجنبها"),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: plan.prohibitedFoods.map((e) => _chip(e, Colors.red)).toList(),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(text, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
    );
  }

  Widget _chip(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(20)),
      child: Text(text, style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: color)),
    );
  }

  Widget _buildLoadingOverlay() {
    return Container(
      color: Colors.black45,
      child: Center(child: CircularProgressIndicator(color: sageGreen)),
    );
  }

  Widget _buildAnalysisResultCard(BuildContext context, NutritionModel meal) {
    bool isWarning = healthGuidance?.contains("⚠️") ?? false;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(child: Text(meal.titleAr, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17))),
              _buildBadge(isWarning ? "تحذير" : "آمن", isWarning ? Colors.red : sageGreen),
            ],
          ),
          const SizedBox(height: 12),
          if (healthGuidance != null)
            Container(
              padding: const EdgeInsets.all(12),
              width: double.infinity,
              decoration: BoxDecoration(
                color: (isWarning ? Colors.red : sageGreen).withOpacity(0.05),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: (isWarning ? Colors.red : sageGreen).withOpacity(0.1)),
              ),
              child: Text(healthGuidance!, style: TextStyle(fontSize: 13, color: isWarning ? Colors.red[900] : sageGreen, fontWeight: FontWeight.w600)),
            ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _nutrientItem("سعرة", "${meal.calories}", Icons.local_fire_department, Colors.orange),
              _nutrientItem("بروتين", meal.protein, Icons.egg_outlined, Colors.brown),
              _nutrientItem("سكر", meal.sugarLevel, Icons.bubble_chart, _getLevelColor(meal.sugarLevel)),
              _nutrientItem("ملح", meal.saltLevel, Icons.waves, _getLevelColor(meal.saltLevel)),
            ],
          ),
          const Divider(height: 30),
          Row(
            children: [
              _healthTag("آمن للسكري", meal.isSafeForDiabetes),
              const SizedBox(width: 8),
              _healthTag("آمن للضغط", meal.isSafeForHypertension),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.grey[700],
                    side: BorderSide(color: Colors.grey[300]!),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  onPressed: () => context.read<AdviceBloc>().add(OnLoadAdvice()),
                  child: const Text("إلغاء"),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: sageGreen,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    elevation: 0,
                  ),
                  onPressed: () {
                    context.read<AdviceBloc>().add(OnConfirmEatMeal(meal, healthGuidance ?? ""));
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: const Text("تم تحديث يومياتك الغذائية بنجاح"),
                        behavior: SnackBarBehavior.floating,
                        backgroundColor: sageGreen,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                    );
                  },
                  child: const Text("سأتناولها", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBadge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(10)),
      child: Text(text, style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
    );
  }
  Widget _nutrientItem(String label, String value, IconData icon, Color color) {
    return Column(
      children: [
        Icon(icon, size: 22, color: color),
        const SizedBox(height: 5),
        Text(label, style: const TextStyle(fontSize: 10, color: Colors.grey)),
        Text(value, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: color)),
      ],
    );
  }

  Widget _healthTag(String title, bool isSafe) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: isSafe ? sageGreen.withOpacity(0.1) : Colors.red.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Icon(isSafe ? Icons.check_circle : Icons.cancel, size: 14, color: isSafe ? sageGreen : Colors.red),
          const SizedBox(width: 4),
          Text(title, style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: isSafe ? sageGreen : Colors.red)),
        ],
      ),
    );
  }
  Color _getLevelColor(String level) {
    switch (level.toLowerCase()) {
      case 'high': return Colors.red;
      case 'medium': return Colors.orange;
      case 'low': return sageGreen;
      default: return Colors.grey;
    }
  }
}