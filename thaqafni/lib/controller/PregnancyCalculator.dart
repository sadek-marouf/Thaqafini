class PregnancyUtils {

  /// 1. حساب الأسبوع الحالي
  /// يأخذ تاريخ LMP ويعيد رقم الأسبوع (من 1 إلى 40 أو 42)
  static int calculateCurrentWeek(DateTime lmp) {
    DateTime today = DateTime.now();

    // حساب الفرق بالأيام بين اليوم وتاريخ آخر دورة
    int totalDays = today.difference(lmp).inDays;

    // الأسبوع هو ناتج قسمة الأيام على 7
    int week = (totalDays / 7).floor();

    // إذا كان الناتج أقل من 1 (في أول أيام) نعتبره الأسبوع الأول
    return week <= 0 ? 1 : week;
  }

  /// 2. حساب اليوم الحالي داخل الأسبوع
  /// مثال: الأسبوع الـ 12 و (3 أيام)
  static int calculateExtraDays(DateTime lmp) {
    int totalDays = DateTime.now().difference(lmp).inDays;
    return totalDays % 7;
  }

  /// 3. حساب تاريخ الولادة المتوقع (EDD)
  /// القاعدة الطبية (Naegele's rule): إضافة 280 يوم (40 أسبوع) لتاريخ LMP
  static DateTime calculateDueDate(DateTime lmp) {
    return lmp.add(const Duration(days: 280));
  }

  /// 4. حساب نسبة التقدم (Progress Percentage)
  /// مفيدة جداً لشريط التقدم (ProgressBar) في الواجهة الرئيسية
  static double calculateProgress(DateTime lmp) {
    int totalDays = DateTime.now().difference(lmp).inDays;
    double progress = totalDays / 280; // تقسيم الأيام الحالية على إجمالي أيام الحمل
    return progress > 1.0 ? 1.0 : progress; // التأكد أن النسبة لا تتخطى 100%
  }
}