import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Achievement {
  final String id;
  final String nameAr;
  final String nameEn;
  final IconData icon;
  bool isUnlocked;

  Achievement({
    required this.id,
    required this.nameAr,
    required this.nameEn,
    required this.icon,
    this.isUnlocked = false,
  });
}

class AchievementProvider extends ChangeNotifier {
  int _currentStreak = 12;
  int _charityDays = 2;
  int _readingDays = 4;

  // Tracks daily completion per day for heatmap (day index -> intensity 0.0-1.0)
  Map<int, double> _commitmentMap = {};

  List<Achievement> _achievements = [
    Achievement(
      id: 'mosque_hero',
      nameAr: 'فارس المسجد',
      nameEn: 'Mosque Hero',
      icon: Icons.mosque,
      isUnlocked: true,
    ),
    Achievement(
      id: 'streak_7',
      nameAr: 'ملتزم لأسبوع',
      nameEn: 'Days Streak 7',
      icon: Icons.calendar_month,
      isUnlocked: true,
    ),
    Achievement(
      id: 'adhkar_master',
      nameAr: 'حافظ الأذكار',
      nameEn: 'Adhkar Master',
      icon: Icons.menu_book,
      isUnlocked: true,
    ),
    Achievement(
      id: 'community_pillar',
      nameAr: 'روح الجماعة',
      nameEn: 'Community Pillar',
      icon: Icons.groups,
      isUnlocked: false,
    ),
    Achievement(
      id: 'streak_30',
      nameAr: 'شهر الإيمان',
      nameEn: 'Days Streak 30',
      icon: Icons.star_outline,
      isUnlocked: false,
    ),
    Achievement(
      id: 'quran_completion',
      nameAr: 'ختم القرآن',
      nameEn: 'Quran Completion',
      icon: Icons.auto_stories,
      isUnlocked: false,
    ),
  ];

  int get currentStreak => _currentStreak;
  int get charityDays => _charityDays;
  int get readingDays => _readingDays;
  Map<int, double> get commitmentMap => _commitmentMap;

  List<Achievement> get unlockedAchievements =>
      _achievements.where((a) => a.isUnlocked).toList();

  List<Achievement> get lockedAchievements =>
      _achievements.where((a) => !a.isUnlocked).toList();

  List<Achievement> get allAchievements => _achievements;

  Future<void> loadFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    _currentStreak = prefs.getInt('current_streak') ?? 12;
    _charityDays = prefs.getInt('charity_days') ?? 2;
    _readingDays = prefs.getInt('reading_days') ?? 4;

    final mapJson = prefs.getString('commitment_map');
    if (mapJson != null) {
      final decoded = jsonDecode(mapJson) as Map<String, dynamic>;
      _commitmentMap = decoded.map(
        (key, value) => MapEntry(int.parse(key), (value as num).toDouble()),
      );
    } else {
      _generateSampleData();
    }

    final achievementsJson = prefs.getString('achievements_state');
    if (achievementsJson != null) {
      final decoded = jsonDecode(achievementsJson) as Map<String, dynamic>;
      for (var a in _achievements) {
        if (decoded.containsKey(a.id)) {
          a.isUnlocked = decoded[a.id] as bool;
        }
      }
    }

    notifyListeners();
  }

  void _generateSampleData() {
    _commitmentMap = {};
    final intensities = [
      0.9,
      0.8,
      0.7,
      0.6,
      0.0,
      0.0,
      0.0,
      0.9,
      0.6,
      0.5,
      0.7,
      1.0,
      0.9,
      0.8,
      0.0,
      0.5,
      0.6,
      0.7,
      1.0,
      0.9,
      1.0,
      0.0,
      0.0,
      0.0,
      0.0,
      0.4,
      0.3,
      0.2,
    ];
    for (int i = 0; i < intensities.length; i++) {
      _commitmentMap[i] = intensities[i];
    }
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('current_streak', _currentStreak);
    await prefs.setInt('charity_days', _charityDays);
    await prefs.setInt('reading_days', _readingDays);
    await prefs.setString(
      'commitment_map',
      jsonEncode(
        _commitmentMap.map((key, value) => MapEntry(key.toString(), value)),
      ),
    );
    await prefs.setString(
      'achievements_state',
      jsonEncode({for (var a in _achievements) a.id: a.isUnlocked}),
    );
  }

  void incrementStreak() {
    _currentStreak++;
    if (_currentStreak >= 7) {
      _achievements.firstWhere((a) => a.id == 'streak_7').isUnlocked = true;
    }
    if (_currentStreak >= 30) {
      _achievements.firstWhere((a) => a.id == 'streak_30').isUnlocked = true;
    }
    notifyListeners();
    _save();
  }
}
