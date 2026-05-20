import 'dart:io';
import 'package:android_intent_plus/android_intent.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:device_info_plus/device_info_plus.dart'; // ستحتاج لإضافة هذه المكتبة في pubspec.yaml

class ExactAlarmHelper {
  static const _key = "asked_exact_alarm";

  /// هل تم طلب الإذن مسبقاً؟
  static Future<bool> _hasAskedBefore() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_key) ?? false;
  }

  /// حفظ أنه تم الطلب
  static Future<void> _setAsked() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_key, true);
  }

  /// فتح إعدادات exact alarm مع حماية من الانهيار
  static Future<void> openExactAlarmSettings() async {
    if (!Platform.isAndroid) return;

    try {
      // التحقق من إصدار الأندرويد
      final deviceInfo = DeviceInfoPlugin();
      final androidInfo = await deviceInfo.androidInfo;
      final sdkInt = androidInfo.version.sdkInt;

      // صلاحية Exact Alarm بدأت من أندرويد 12 (SDK 31)
      // إذا كان الجهاز أقدم، لا نحتاج لفتح هذه الصفحة أصلاً
      if (sdkInt >= 31) {
        final intent = AndroidIntent(
          action: 'android.settings.REQUEST_SCHEDULE_EXACT_ALARM',
          data: 'package:com.example.thaqafni', // تأكد أن هذا هو اسم الباكج الخاص بك
        );
        await intent.launch();
      } else {
        print("الجهاز يعمل بإصدار أندرويد $sdkInt، لا يحتاج لطلب صلاحية Exact Alarm");
      }
    } catch (e) {
      // في حال فشل الـ Intent لأي سبب، التطبيق لن ينهار
      print("فشل فتح إعدادات المنبه: $e");
    }
  }

  /// يتم استدعاؤها عند أول تشغيل
  static Future<void> checkAndRequest() async {
    // نضعها في try-catch أيضاً لضمان استمرار تشغيل الدالة main
    try {
      final asked = await _hasAskedBefore();

      if (!asked) {
        await openExactAlarmSettings();
        await _setAsked();
      }
    } catch (e) {
      print("خطأ في فحص صلاحيات المنبه: $e");
    }
  }
}