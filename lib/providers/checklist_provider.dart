import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum PrayerLocation { none, mosque, home }

class PrayerEntry {
  final String name;
  bool isCompleted;
  PrayerLocation location;
  int streak;

  PrayerEntry({
    required this.name,
    this.isCompleted = false,
    this.location = PrayerLocation.none,
    this.streak = 0,
  });

  Map<String, dynamic> toJson() => {
    'name': name,
    'isCompleted': isCompleted,
    'location': location.index,
    'streak': streak,
  };

  factory PrayerEntry.fromJson(Map<String, dynamic> json) => PrayerEntry(
    name: json['name'],
    isCompleted: json['isCompleted'] ?? false,
    location: PrayerLocation.values[json['location'] ?? 0],
    streak: json['streak'] ?? 0,
  );
}

class SunnahEntry {
  final String name;
  bool isCompleted;

  SunnahEntry({required this.name, this.isCompleted = false});

  Map<String, dynamic> toJson() => {'name': name, 'isCompleted': isCompleted};

  factory SunnahEntry.fromJson(Map<String, dynamic> json) => SunnahEntry(
    name: json['name'],
    isCompleted: json['isCompleted'] ?? false,
  );
}

class BehaviorEntry {
  final String name;
  double value;

  BehaviorEntry({required this.name, this.value = 0.5});

  Map<String, dynamic> toJson() => {'name': name, 'value': value};

  factory BehaviorEntry.fromJson(Map<String, dynamic> json) => BehaviorEntry(
    name: json['name'],
    value: (json['value'] ?? 0.5).toDouble(),
  );
}

class ChecklistProvider extends ChangeNotifier {
  int _currentTabIndex = 0;
  int get currentTabIndex => _currentTabIndex;

  String? _scrollToSection;
  String? get scrollToSection => _scrollToSection;

  void setTabIndex(int index) {
    _currentTabIndex = index;
    notifyListeners();
  }

  void setScrollToSection(String? section) {
    _scrollToSection = section;
    notifyListeners();
  }

  void clearScrollToSection() {
    _scrollToSection = null;
  }

  List<PrayerEntry> _prayers = [
    PrayerEntry(name: 'الفجر', streak: 0),
    PrayerEntry(name: 'الظهر', streak: 0),
    PrayerEntry(name: 'العصر', streak: 0),
    PrayerEntry(name: 'المغرب', streak: 0),
    PrayerEntry(name: 'العشاء', streak: 0),
  ];

  List<SunnahEntry> _sunnahs = [
    SunnahEntry(name: 'سنة الفجر'),
    SunnahEntry(name: 'سنة الظهر'),
    SunnahEntry(name: 'سنة العصر'),
    SunnahEntry(name: 'سنة المغرب'),
    SunnahEntry(name: 'سنة العشاء'),
  ];

  List<SunnahEntry> _athkar = [
    SunnahEntry(name: 'اذكار الصباح'),
    SunnahEntry(name: 'اذكار المساء'),
  ];

  List<SunnahEntry> _others = [
    SunnahEntry(name: 'صلاة الضحى'),
    SunnahEntry(name: 'قيام الليل'),
    SunnahEntry(name: 'صلاة الوتر'),
  ];

  List<BehaviorEntry> _behaviors = [
    BehaviorEntry(name: 'بر الوالدين', value: 0),
    BehaviorEntry(name: 'التعامل مع الإخوة', value: 0),
  ];

  Map<String, dynamic> _history = {};
  int _quoteIndex = 0;
  String _installDate = '';
  final List<String> _quranicQuotes = [
    '﴿ قَدْ أَفْلَحَ مَن زَكَّاهَا﴾',
    '﴿ مِّنَ الْمُؤْمِنِينَ رِجَالٌ صَدَقُوا مَا عَاهَدُوا اللَّهَ عَلَيْهِ  فَمِنْهُم مَّن قَضَىٰ نَحْبَهُ وَمِنْهُم مَّن يَنتَظِرُ  وَمَا بَدَّلُوا تَبْدِيلًا﴾',
  ];

  List<PrayerEntry> get prayers => _prayers;
  List<SunnahEntry> get sunnahs => _sunnahs;
  List<SunnahEntry> get athkar => _athkar;
  List<SunnahEntry> get others => _others;
  List<BehaviorEntry> get behaviors => _behaviors;
  Map<String, dynamic> get history => _history;
  String get installDate => _installDate;
  String get currentQuote =>
      _quranicQuotes[_quoteIndex % _quranicQuotes.length];

  int get commitmentDaysCount {
    int count = 0;

    // 1. Check history
    _history.forEach((date, dayData) {
      bool hasCompletedItem = false;

      // Check prayers
      final prayersList = dayData['prayers'] as List?;
      if (prayersList != null) {
        if (prayersList.any((p) => p['isCompleted'] == true)) {
          hasCompletedItem = true;
        }
      }

      // Check sunnahs
      if (!hasCompletedItem) {
        final sunnahsList = dayData['sunnahs'] as List?;
        if (sunnahsList != null) {
          if (sunnahsList.any((s) => s['isCompleted'] == true)) {
            hasCompletedItem = true;
          }
        }
      }

      // Check athkar
      if (!hasCompletedItem) {
        final athkarList = dayData['athkar'] as List?;
        if (athkarList != null) {
          if (athkarList.any((a) => a['isCompleted'] == true)) {
            hasCompletedItem = true;
          }
        }
      }

      // Check others
      if (!hasCompletedItem) {
        final othersList = dayData['others'] as List?;
        if (othersList != null) {
          if (othersList.any((o) => o['isCompleted'] == true)) {
            hasCompletedItem = true;
          }
        }
      }

      // Check behaviors
      if (!hasCompletedItem) {
        final behaviorsList = dayData['behaviors'] as List?;
        if (behaviorsList != null) {
          if (behaviorsList.any(
            (b) => (b['value'] as num?) != null && b['value'] > 0,
          )) {
            hasCompletedItem = true;
          }
        }
      }

      if (hasCompletedItem) {
        count++;
      }
    });

    // 2. Check today
    bool hasCompletedToday =
        _prayers.any((p) => p.isCompleted) ||
        _sunnahs.any((s) => s.isCompleted) ||
        _athkar.any((a) => a.isCompleted) ||
        _others.any((o) => o.isCompleted) ||
        _behaviors.any((b) => b.value > 0);

    if (hasCompletedToday) {
      count++;
    }

    return count;
  }

  int get completedPrayers => _prayers.where((p) => p.isCompleted).length;

  int get mosquePrayers =>
      _prayers.where((p) => p.location == PrayerLocation.mosque).length;

  int get homePrayers =>
      _prayers.where((p) => p.location == PrayerLocation.home).length;

  int get completedSunnahs => _sunnahs.where((s) => s.isCompleted).length;

  int get completedAthkar => _athkar.where((s) => s.isCompleted).length;

  int get completedOthers => _others.where((s) => s.isCompleted).length;

  double get berWalden =>
      _behaviors.firstWhere((b) => b.name == 'بر الوالدين').value;
  //
  // double get dailyProgress {
  //   int totalTasks = _prayers.length + _sunnahs.length + _behaviors.length;
  //   int completedTasks = completedPrayers + completedSunnahs;
  //   double behaviorTotal = _behaviors.isEmpty
  //       ? 0
  //       : (_behaviors.fold(0.0,(prev , e) => prev + e.value) / 400 ) * 100;
  //   return (completedTasks + behaviorTotal) / totalTasks;
  // }

  double get dailyProgress {
    // --- First Half: Prayers (2/3) + Sunnahs & Others (1/3) ---

    // double prayerScore = _prayers.isEmpty ? 0 : completedPrayers / _prayers.length;
    double prayerScore =
        _prayers
            .where((p) => p.isCompleted)
            .fold(
              0.0,
              (prev, p) =>
                  p.location == PrayerLocation.mosque ? prev + 1 : prev + 0.5,
            ) /
        _prayers.length;

    int totalSunnahsAthkarOthers =
        _sunnahs.length + _athkar.length + _others.length;
    int completedSunnahsAthkarOthers =
        completedSunnahs + completedAthkar + completedOthers;
    double sunnahScore = totalSunnahsAthkarOthers == 0
        ? 0
        : completedSunnahsAthkarOthers / totalSunnahsAthkarOthers;

    double firstHalf = (prayerScore * (2 / 3)) + (sunnahScore * (1 / 3));

    // --- Second Half: بر الوالدين (2/3) + التعامل مع الإخوة (1/3) ---
    BehaviorEntry barAlWalidayn = _behaviors.firstWhere(
      (b) => b.name == 'بر الوالدين',
    );
    BehaviorEntry dealings = _behaviors.firstWhere(
      (b) => b.name == 'التعامل مع الإخوة',
    );

    double secondHalf =
        (barAlWalidayn.value * (2 / 3)) + (dealings.value * (1 / 3));

    return ((firstHalf * 0.5) + (secondHalf * 0.5)).clamp(0.0, 1.0);
  }

  Future<void> loadFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    final prayersJson = prefs.getString('prayers');
    final sunnahsJson = prefs.getString('sunnahs');
    final athkarJson = prefs.getString('athkar');
    final othersJson = prefs.getString('others');
    final behaviorsJson = prefs.getString('behaviors');
    final historyJson = prefs.getString('history');
    final lastDate = prefs.getString('last_date');
    _quoteIndex = prefs.getInt('quote_index') ?? 0;
    final today = DateTime.now().toIso8601String().substring(0, 10);

    if (historyJson != null) {
      _history = jsonDecode(historyJson);
    }

    _installDate = prefs.getString('install_date') ?? '';
    if (_installDate.isEmpty) {
      if (_history.isNotEmpty) {
        final sortedDates = _history.keys.toList()..sort();
        _installDate = sortedDates.first;
      } else {
        _installDate = today;
      }
      await prefs.setString('install_date', _installDate);
    }

    if (prayersJson != null) {
      _prayers = (jsonDecode(prayersJson) as List)
          .map((e) => PrayerEntry.fromJson(e))
          .toList();
    }
    if (sunnahsJson != null) {
      _sunnahs = (jsonDecode(sunnahsJson) as List)
          .map((e) => SunnahEntry.fromJson(e))
          .toList();
    }
    if (athkarJson != null) {
      _athkar = (jsonDecode(athkarJson) as List)
          .map((e) => SunnahEntry.fromJson(e))
          .toList();
    }
    if (othersJson != null) {
      _others = (jsonDecode(othersJson) as List)
          .map((e) => SunnahEntry.fromJson(e))
          .toList();
    }
    if (behaviorsJson != null) {
      _behaviors = (jsonDecode(behaviorsJson) as List)
          .map((e) => BehaviorEntry.fromJson(e))
          .toList();
    }

    if (lastDate != null && lastDate != today) {
      await _saveToHistory(prefs, lastDate);
      _resetDaily();
    } else if (lastDate == null) {
      _saveAll();
    }

    notifyListeners();
  }

  Future<void> checkAndResetIfNewDay() async {
    final prefs = await SharedPreferences.getInstance();
    final lastDate = prefs.getString('last_date');
    final today = DateTime.now().toIso8601String().substring(0, 10);

    if (lastDate != null && lastDate != today) {
      await _saveToHistory(prefs, lastDate);
      _resetDaily();
      notifyListeners();
    }
  }

  Future<void> _saveToHistory(SharedPreferences prefs, String date) async {
    _history[date] = {
      'prayers': _prayers.map((e) => e.toJson()).toList(),
      'sunnahs': _sunnahs.map((e) => e.toJson()).toList(),
      'athkar': _athkar.map((e) => e.toJson()).toList(),
      'others': _others.map((e) => e.toJson()).toList(),
      'behaviors': _behaviors.map((e) => e.toJson()).toList(),
      'progress': dailyProgress,
    };

    await prefs.setString('history', jsonEncode(_history));
  }

  void _resetDaily() {
    for (var p in _prayers) {
      p.isCompleted = false;
      p.location = PrayerLocation.none;
    }
    for (var s in _sunnahs) {
      s.isCompleted = false;
    }
    for (var a in _athkar) {
      a.isCompleted = false;
    }
    for (var o in _others) {
      o.isCompleted = false;
    }
    for (var b in _behaviors) {
      b.value = 0.0;
    }
    _saveAll();
  }

  Future<void> _saveAll() async {
    final prefs = await SharedPreferences.getInstance();
    final today = DateTime.now().toIso8601String().substring(0, 10);
    await prefs.setString('last_date', today);
    await prefs.setString(
      'prayers',
      jsonEncode(_prayers.map((e) => e.toJson()).toList()),
    );
    await prefs.setString(
      'sunnahs',
      jsonEncode(_sunnahs.map((e) => e.toJson()).toList()),
    );
    await prefs.setString(
      'athkar',
      jsonEncode(_athkar.map((e) => e.toJson()).toList()),
    );
    await prefs.setString(
      'others',
      jsonEncode(_others.map((e) => e.toJson()).toList()),
    );
    await prefs.setString(
      'behaviors',
      jsonEncode(_behaviors.map((e) => e.toJson()).toList()),
    );
    await prefs.setInt('quote_index', _quoteIndex);
  }

  void nextQuote() {
    _quoteIndex = (_quoteIndex + 1) % _quranicQuotes.length;
    _saveAll();
    notifyListeners();
  }

  void togglePrayer(int index) {
    _prayers[index].isCompleted = !_prayers[index].isCompleted;
    if (_prayers[index].isCompleted) {
      _prayers[index].location = PrayerLocation.mosque;
    } else {
      _prayers[index].location = PrayerLocation.none;
    }
    notifyListeners();
    _saveAll();
  }

  void setPrayerLocation(int index, PrayerLocation location) {
    _prayers[index].location = location;
    _prayers[index].isCompleted = true;
    notifyListeners();
    _saveAll();
  }

  void toggleSunnah(int index) {
    _sunnahs[index].isCompleted = !_sunnahs[index].isCompleted;
    notifyListeners();
    _saveAll();
  }

  void markAllSunnahs(bool completed) {
    for (var s in _sunnahs) {
      s.isCompleted = completed;
    }
    notifyListeners();
    _saveAll();
  }

  void toggleOther(int index) {
    _others[index].isCompleted = !_others[index].isCompleted;
    notifyListeners();
    _saveAll();
  }

  void markAllOthers(bool completed) {
    for (var s in _others) {
      s.isCompleted = completed;
    }
    notifyListeners();
    _saveAll();
  }

  void toggleAthkar(int index) {
    _athkar[index].isCompleted = !_athkar[index].isCompleted;
    notifyListeners();
    _saveAll();
  }

  void markAllAthkar(bool completed) {
    for (var s in _athkar) {
      s.isCompleted = completed;
    }
    notifyListeners();
    _saveAll();
  }

  void setAthkarCompleted(int index, bool completed) {
    if (_athkar[index].isCompleted != completed) {
      _athkar[index].isCompleted = completed;
      notifyListeners();
      _saveAll();
    }
  }

  void setBehaviorValue(int index, double value) {
    _behaviors[index].value = value;
    notifyListeners();
    _saveAll();
  }
}
