import 'dart:io';
import 'package:flutter/material.dart'; // إضافية لضمان وجود WidgetsFlutterBinding
import 'package:device_info_plus/device_info_plus.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:firebase_core/firebase_core.dart'; // ضرورية للتهيئة
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;
import 'package:workmanager/workmanager.dart';

/// ========================================================
/// 1️⃣ دالة الـ Callback الخاصة بـ WorkManager (خارج الكلاس)
/// ========================================================
@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    // 🔥 خطوة حاسمة لنسخة الـ Release: تهيئة البيئة داخل الـ Isolate المعزول
    WidgetsFlutterBinding.ensureInitialized();

    try {
      // تهيئة Firebase ضرورية جداً إذا كنت ستستخدم Firestore في الخلفية
      await Firebase.initializeApp();
    } catch (e) {
      // إذا كانت مهيأة مسبقاً لا مشكلة
      print("Firebase already initialized or error: $e");
    }

    // تهيئة الإشعارات وتوقيت المنطقة
    await NotificationService.initLocalNotifications();

    print("🚀 WorkManager task running: $task");

    String? category = inputData?['category'];

    // التحقق من الإعدادات في الخلفية
    if (category != null) {
      bool enabled = await NotificationService.isNotificationEnabled(category);
      if (!enabled) {
        print("🚫 تم إلغاء الإشعار بناءً على إعدادات المستخدم: $category");
        return Future.value(true);
      }
    }

    await NotificationService.showLocalNotification(
      title: inputData?['title'] ?? 'تذكير',
      body: inputData?['body'] ?? '',
    );

    return Future.value(true);
  });
}

/// ========================================================
/// 2️⃣ كلاس خدمة الإشعارات (معدل ومصحح)
/// ========================================================
class NotificationService {
  // 🔹 Firebase Instances
  final FirebaseMessaging _fcm = FirebaseMessaging.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // 🔹 Local Notifications
  static final FlutterLocalNotificationsPlugin _localNotifications = FlutterLocalNotificationsPlugin();
  static FlutterLocalNotificationsPlugin get localNotifications => _localNotifications;

  // 🔹 WorkManager Task Name
  static const String vaccineReminderTask = "vaccineReminderTask";

  /// ---------------------------------------------------
  /// التحقق من حالة التنبيهات في Firestore (مع معالجة الأخطاء)
  /// ---------------------------------------------------
  static Future<bool> isNotificationEnabled(String category) async {
    try {
      final User? user = FirebaseAuth.instance.currentUser;
      if (user == null) return true; // إذا لم يوجد مستخدم نفترض التفعيل

      // محاولة جلب الإعدادات بمهلة زمنية لتجنب التعليق الأبدي في الـ Release
      final doc = await FirebaseFirestore.instance
          .collection('PregnantWomen')
          .doc(user.uid)
          .get()
          .timeout(const Duration(seconds: 5));

      if (doc.exists && doc.data() != null) {
        return doc.data()![category] ?? true;
      }
    } catch (e) {
      print("⚠️ Error checking notification settings: $e");
    }
    return true; // القيمة الافتراضية عند الفشل
  }

  /// ---------------------------------------------------
  /// تهيئة الإشعارات والمناطق الزمنية
  /// ---------------------------------------------------
  static Future<void> initLocalNotifications() async {
    tz.initializeTimeZones();

    String finalTimezoneName = 'Asia/Riyadh'; // القيمة الافتراضية

    try {
      final dynamic timezoneResult = await FlutterTimezone.getLocalTimezone()
          .timeout(const Duration(seconds: 3));

      if (timezoneResult != null) {
        String raw = timezoneResult.toString(); // ستكون مثلاً: TimezoneInfo(Asia/Damascus, ...)

        if (raw.contains('(')) {
          // استخراج ما بين القوس والفاصلة (مثلاً Asia/Damascus)
          finalTimezoneName = raw.split('(').last.split(',').first.trim();
        } else {
          finalTimezoneName = raw;
        }
      }
      print("✅ تم استخراج المنطقة الزمنية بنجاح: $finalTimezoneName");
    } catch (e) {
      print("⚠️ فشل الاستخراج، سيتم استخدام الرياض: $e");
      finalTimezoneName = 'Asia/Riyadh';
    }

    // 2. تعيين الموقع في مكتبة timezone
    try {
      tz.setLocalLocation(tz.getLocation(finalTimezoneName));
    } catch (e) {
      // إذا كان الاسم المجلوب غير مدعوم في قاعدة بيانات tz
      print("❌ المنطقة المجلوبة غير مدعومة، العودة للرياض");
      tz.setLocalLocation(tz.getLocation('Asia/Riyadh'));
    }

    // 3. إكمال إعدادات الإشعارات
    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const initSettings = InitializationSettings(android: androidSettings);

    await _localNotifications.initialize(settings: initSettings);

    final androidImplementation = _localNotifications.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();

    if (Platform.isAndroid) {
      await androidImplementation?.requestNotificationsPermission();
    }
  }

  /// ---------------------------------------------------
  /// حفظ توكن FCM في Firestore
  /// ---------------------------------------------------
  Future<void> saveDeviceToken(String userId) async {
    try {
      final settings = await _fcm.requestPermission();
      if (settings.authorizationStatus == AuthorizationStatus.authorized) {
        final token = await _fcm.getToken();
        if (token != null) {
          await _firestore
              .collection('PregnantWomen')
              .doc(userId)
              .update({'fcmToken': token});
          print("✅ FCM Token Saved");
        }
      }
    } catch (e) {
      print("❌ Error saving FCM token: $e");
    }
  }

  /// ---------------------------------------------------
  /// الاستماع لإشعارات FCM المباشرة
  /// ---------------------------------------------------
  void listenToNotifications() {
    FirebaseMessaging.onMessage.listen((message) {
      showLocalNotification(
        title: message.notification?.title ?? "تنبيه جديد",
        body: message.notification?.body ?? "",
        category: 'consultationNotify',
      );
    });
  }

  /// ---------------------------------------------------
  /// عرض إشعار فوري (بسيط ومباشر)
  /// ---------------------------------------------------
  static Future<void> showLocalNotification({
    required String title,
    required String body,
    String? category,
  }) async {
    if (category != null) {
      bool enabled = await isNotificationEnabled(category);
      if (!enabled) return;
    }

    const androidDetails = AndroidNotificationDetails(
      'general_channel',
      'تنبيهات عامة',
      channelDescription: 'قناة الإشعارات العامة للتطبيق',
      importance: Importance.max,
      priority: Priority.high,
    );

    const details = NotificationDetails(android: androidDetails);

    await _localNotifications.show(
      id: DateTime.now().millisecondsSinceEpoch.remainder(100000),
      title: title,
      body: body,
      notificationDetails: details,
    );
  }

  /// ---------------------------------------------------
  /// جدولة إشعار دقيق (مع فحص إصدار الأندرويد لمنع الانهيار)
  /// ---------------------------------------------------
  static Future<void> scheduleNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledDate,
    String? category,
  }) async {
    // 1. فحص الإعدادات قبل الجدولة
    if (category != null) {
      bool enabled = await isNotificationEnabled(category);
      if (!enabled) return;
    }

    final tzDate = tz.TZDateTime.from(scheduledDate, tz.local);
    final now = tz.TZDateTime.now(tz.local);

    if (tzDate.isBefore(now)) return;

    // 2. تحديد وضع الجدولة بناءً على إصدار الأندرويد
    AndroidScheduleMode scheduleMode = AndroidScheduleMode.exactAllowWhileIdle;

    if (Platform.isAndroid) {
      try {
        DeviceInfoPlugin deviceInfo = DeviceInfoPlugin();
        AndroidDeviceInfo androidInfo = await deviceInfo.androidInfo;
        if (androidInfo.version.sdkInt < 31) {
          scheduleMode = AndroidScheduleMode.inexactAllowWhileIdle;
        }
      } catch (e) {
        scheduleMode = AndroidScheduleMode.inexactAllowWhileIdle;
      }
    }

    const androidDetails = AndroidNotificationDetails(
      'vaccine_channel',
      'تذكير اللقاحات',
      channelDescription: 'قناة تذكير بمواعيد اللقاحات',
      importance: Importance.max,
      priority: Priority.high,
    );

    // 3. الجدولة الفعلية
    await _localNotifications.zonedSchedule(
      id: id,
      title: title,
      body: body,
      scheduledDate: tzDate,
      notificationDetails:  NotificationDetails(android: androidDetails),
      androidScheduleMode: scheduleMode,

    );

    // 4. نسخة احتياطية عبر WorkManager في حال تم إغلاق التطبيق تماماً
    final duration = scheduledDate.difference(DateTime.now());
    if (duration.inSeconds > 0) {
      await Workmanager().registerOneOffTask(
        id.toString(),
        vaccineReminderTask,
        initialDelay: duration,
        inputData: {
          'title': title,
          'body': body,
          'category': category
        },
      );
    }
  }

  /// ---------------------------------------------------
  /// جدولة مواعيد اللقاحات
  /// ---------------------------------------------------
  static Future<void> scheduleVaccineReminders({
    required String babyName,
    required String vaccineName,
    required DateTime nextDoseDate,
  }) async {
    final now = DateTime.now();
    final dayBefore = nextDoseDate.subtract(const Duration(days: 1));

    if (dayBefore.isAfter(now)) {
      await scheduleNotification(
        id: DateTime.now().millisecondsSinceEpoch.remainder(50000),
        title: "تذكير لقاح (غداً)",
        body: "غداً موعد لقاح $vaccineName للطفل $babyName",
        scheduledDate: dayBefore,
        category: 'vaccinationNotify',
      );
    }

    if (nextDoseDate.isAfter(now)) {
      await scheduleNotification(
        id: DateTime.now().millisecondsSinceEpoch.remainder(50000) + 1,
        title: "موعد اللقاح اليوم",
        body: "اليوم هو موعد لقاح $vaccineName للطفل $babyName",
        scheduledDate: nextDoseDate,
        category: 'vaccinationNotify',
      );
    }
  }
}