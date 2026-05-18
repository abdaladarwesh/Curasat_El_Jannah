import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:hijri/hijri_calendar.dart';
import '../services/notification_service.dart';

class UserProvider extends ChangeNotifier {
  String _name = '';
  String _profileImagePath = '';
  bool _isSetupComplete = false;
  bool _prayerNotifications = true;
  bool _dailyReminders = false;
  bool _hourlyReminders = false;
  bool _nightMode = false;
  String _language = 'العربية';
  String _memberSince = '';

  String get name => _name;
  String get profileImagePath => _profileImagePath;
  bool get isSetupComplete => _isSetupComplete;
  bool get prayerNotifications => _prayerNotifications;
  bool get dailyReminders => _dailyReminders;
  bool get hourlyReminders => _hourlyReminders;
  bool get nightMode => _nightMode;
  String get language => _language;
  String get memberSince => _memberSince;

  String get memberSinceHijri {
    if (_memberSince.isEmpty) {
      return '';
    }
    try {
      DateTime dt;
      if (_memberSince.length == 4) {
        dt = DateTime(int.parse(_memberSince), 1, 1);
      } else {
        dt = DateTime.parse(_memberSince);
      }
      final hijriDate = HijriCalendar.fromDate(dt);
      return hijriDate.toFormat("dd MMMM yyyy");
    } catch (_) {
      return '';
    }
  }

  Future<void> loadFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    _name = prefs.getString('user_name') ?? '';
    _profileImagePath = prefs.getString('profile_image_path') ?? '';
    _isSetupComplete = prefs.getBool('is_setup_complete') ?? false;
    _prayerNotifications = prefs.getBool('prayer_notifications') ?? true;
    _dailyReminders = prefs.getBool('daily_reminders') ?? false;
    _hourlyReminders = prefs.getBool('hourly_reminders') ?? false;
    _nightMode = prefs.getBool('night_mode') ?? false;
    _language = prefs.getString('language') ?? 'العربية';
    _memberSince =
        prefs.getString('install_date') ??
        prefs.getString('member_since') ??
        '';
    if (_isSetupComplete && _memberSince.isEmpty) {
      _memberSince = DateTime.now().toIso8601String();
      await prefs.setString('member_since', _memberSince);
    }

    // Reschedule/verify reminder on startup if enabled
    if (_hourlyReminders) {
      NotificationService.scheduleHourlyReminder();
    }

    notifyListeners();
  }

  Future<void> setName(String name) async {
    _name = name;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_name', name);
    notifyListeners();
  }

  Future<void> setProfileImage(String path) async {
    _profileImagePath = path;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('profile_image_path', path);
    notifyListeners();
  }

  Future<void> completeSetup(String name) async {
    _name = name;
    _isSetupComplete = true;
    _memberSince = DateTime.now().toIso8601String();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_name', name);
    await prefs.setBool('is_setup_complete', true);
    await prefs.setString('member_since', _memberSince);
    await prefs.setString('install_date', _memberSince.split('T')[0]);
    notifyListeners();
  }

  Future<void> setPrayerNotifications(bool value) async {
    _prayerNotifications = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('prayer_notifications', value);
    notifyListeners();
  }

  Future<void> setDailyReminders(bool value) async {
    _dailyReminders = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('daily_reminders', value);
    notifyListeners();
  }

  Future<void> setHourlyReminders(bool value) async {
    _hourlyReminders = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('hourly_reminders', value);

    if (value) {
      final granted = await NotificationService.requestPermissions();
      if (granted) {
        await NotificationService.scheduleHourlyReminder();
      } else {
        // If not granted, toggle it back to false
        _hourlyReminders = false;
        await prefs.setBool('hourly_reminders', false);
      }
    } else {
      await NotificationService.cancelHourlyReminder();
    }
    notifyListeners();
  }

  Future<void> setNightMode(bool value) async {
    _nightMode = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('night_mode', value);
    notifyListeners();
  }

  Future<void> setLanguage(String lang) async {
    _language = lang;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('language', lang);
    notifyListeners();
  }
}
