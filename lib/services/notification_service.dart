import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'package:flutter_timezone/flutter_timezone.dart';

class NotificationService {
  static final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();

  static FlutterLocalNotificationsPlugin get plugin => _notificationsPlugin;

  /// Initializes the local notification service
  static Future<void> init() async {
    // Initialize timezone database
    tz.initializeTimeZones();
    try {
      final timezoneInfo = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(timezoneInfo.identifier));
    } catch (e) {
      // Fallback if timezone fetching fails
      tz.setLocalLocation(tz.getLocation('UTC'));
    }

    // Android Settings
    const AndroidInitializationSettings androidInitializationSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    // iOS Settings
    const DarwinInitializationSettings iosInitializationSettings =
        DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        );

    // Windows Settings
    const WindowsInitializationSettings windowsInitializationSettings =
        WindowsInitializationSettings(
      appName: 'كراسة الجنة',
      appUserModelId: 'com.example.curasat_eljana',
      guid: '9db2cd10-8484-482d-8b01-8fcb7c7b80a2', 
    );

    const InitializationSettings initializationSettings =
        InitializationSettings(
          android: androidInitializationSettings,
          iOS: iosInitializationSettings,
          windows: windowsInitializationSettings,
        );

    await _notificationsPlugin.initialize(
      settings: initializationSettings,
      onDidReceiveNotificationResponse: (NotificationResponse details) {
        // Handle notification click if needed
      },
    );
  }

  /// Request permissions for showing notifications
  static Future<bool> requestPermissions() async {
    // Request Android 13+ POST_NOTIFICATIONS permission
    final androidImplementation = _notificationsPlugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();

    bool androidGranted = false;
    if (androidImplementation != null) {
      androidGranted =
          await androidImplementation.requestNotificationsPermission() ?? false;
    } else {
      androidGranted = true; // Not android, or older sdk
    }

    // Request iOS permissions
    final iosImplementation = _notificationsPlugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >();

    bool iosGranted = false;
    if (iosImplementation != null) {
      iosGranted =
          await iosImplementation.requestPermissions(
            alert: true,
            badge: true,
            sound: true,
          ) ??
          false;
    } else {
      iosGranted = true; // Not iOS
    }

    return androidGranted || iosGranted;
  }

  /// Schedules a periodic local notification every hour
  static Future<void> scheduleHourlyReminder() async {
    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
          'hourly_reminder_channel',
          'تنبيهات كراسة الجنة',
          channelDescription:
              'تنبيهات تذكيرية لمراجعة الطاعات والأذكار كل ساعة',
          importance: Importance.max,
          priority: Priority.high,
          playSound: true,
        );

    const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const NotificationDetails platformDetails = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    // Cancel existing reminder first to prevent multiple instances
    await cancelHourlyReminder();

    await _notificationsPlugin.periodicallyShow(
      id: 100,
      title: 'كراسة الجنة ',
      body:
          '﴿أَلَا بِذِكْرِ اللَّهِ تَطْمَئِنُّ الْقُلُوبُ﴾.. حان وقت تفقد كراسة الجنة وتسجيل طاعاتك اليومية ✨',
      repeatInterval: RepeatInterval.hourly,
      notificationDetails: platformDetails,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    );
  }

  /// Cancels the hourly reminder
  static Future<void> cancelHourlyReminder() async {
    await _notificationsPlugin.cancel(id: 100);
  }
}
