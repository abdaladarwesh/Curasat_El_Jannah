import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../providers/checklist_provider.dart';
import '../widgets/glass_card.dart';

class AthkarScreen extends StatefulWidget {
  final int? initialTab; // 0 for morning, 1 for evening
  const AthkarScreen({super.key, this.initialTab});

  @override
  State<AthkarScreen> createState() => _AthkarScreenState();
}

class _AthkarScreenState extends State<AthkarScreen> {
  List<dynamic> _sabahAthkar = [];
  List<dynamic> _messaAthkar = [];
  bool _isLoading = true;
  int _selectedTab = 0; // 0 = Morning (الصباح), 1 = Evening (المساء)

  final ScrollController _scrollController = ScrollController();
  final Map<int, GlobalKey> _itemKeys = {};
  Timer? _saveDebounce;

  @override
  void initState() {
    super.initState();
    _loadAllAthkarAndProgress();
  }

  @override
  void dispose() {
    if (_saveDebounce?.isActive ?? false) {
      _saveDebounce!.cancel();
      // Flush the counts we already have; the provider sync needs a context
      // that is about to go away, and it has been kept current on every tap.
      _writeProgress();
    }
    _scrollController.dispose();
    super.dispose();
  }

  /// Counting a zekr is a rapid tap gesture, so the writes are coalesced into
  /// one per pause instead of three preference writes per tap.
  void _scheduleSave() {
    _saveDebounce?.cancel();
    _saveDebounce = Timer(const Duration(milliseconds: 400), _writeProgress);
  }

  Future<void> _loadAllAthkarAndProgress() async {
    try {
      // 1. Load Morning Athkar
      final String sabahResponse = await rootBundle.loadString('assets/athkar_sabah.json');
      final sabahData = json.decode(sabahResponse);
      final List<dynamic> sabahContent = sabahData['content'] as List<dynamic>;

      _sabahAthkar = sabahContent.map((item) {
        return {
          'text': item['zekr'] as String? ?? '',
          'targetCount': item['repeat'] as int? ?? 1,
          'bless': item['bless'] as String? ?? '',
          'currentCount': 0,
        };
      }).toList();

      // 2. Load Evening Athkar
      final String messaResponse = await rootBundle.loadString('assets/athkar_messa.json');
      final messaData = json.decode(messaResponse);
      final List<dynamic> messaContent = messaData['content'] as List<dynamic>;

      _messaAthkar = messaContent.map((item) {
        return {
          'text': item['zekr'] as String? ?? '',
          'targetCount': item['repeat'] as int? ?? 1,
          'bless': item['bless'] as String? ?? '',
          'currentCount': 0,
        };
      }).toList();

      // 3. Load Saved Progress from SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      final savedDate = prefs.getString('athkar_progress_date');
      final today = DateTime.now().toIso8601String().substring(0, 10);

      if (savedDate == today) {
        // Load Sabah progress
        final sabahProgressString = prefs.getString('athkar_sabah_progress_counts');
        if (sabahProgressString != null) {
          final List<dynamic> loadedCounts = json.decode(sabahProgressString);
          for (int i = 0; i < _sabahAthkar.length && i < loadedCounts.length; i++) {
            _sabahAthkar[i]['currentCount'] = loadedCounts[i] as int;
          }
        }
        // Load Messa progress
        final messaProgressString = prefs.getString('athkar_messa_progress_counts');
        if (messaProgressString != null) {
          final List<dynamic> loadedCounts = json.decode(messaProgressString);
          for (int i = 0; i < _messaAthkar.length && i < loadedCounts.length; i++) {
            _messaAthkar[i]['currentCount'] = loadedCounts[i] as int;
          }
        }
      } else {
        // Different day or no progress, reset and update date
        await prefs.setString('athkar_progress_date', today);
        await prefs.remove('athkar_sabah_progress_counts');
        await prefs.remove('athkar_messa_progress_counts');
      }

      // 4. Determine initial selected tab
      if (widget.initialTab != null) {
        _selectedTab = widget.initialTab!.clamp(0, 1);
      } else {
        // Smart fallback based on time of day (12 PM to 3 AM is Evening, 3 AM to 12 PM is Morning)
        final int hour = DateTime.now().hour;
        _selectedTab = (hour >= 12 || hour < 3) ? 1 : 0;
      }

      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint("Error loading Athkar data: $e");
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _writeProgress() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final today = DateTime.now().toIso8601String().substring(0, 10);

      await prefs.setString('athkar_progress_date', today);

      final sabahCounts = _sabahAthkar.map((e) => e['currentCount'] as int).toList();
      await prefs.setString('athkar_sabah_progress_counts', json.encode(sabahCounts));

      final messaCounts = _messaAthkar.map((e) => e['currentCount'] as int).toList();
      await prefs.setString('athkar_messa_progress_counts', json.encode(messaCounts));
    } catch (e) {
      debugPrint("Error saving progress: $e");
    }
  }

  /// Keeps the checklist cards in step with the counter right away, without
  /// touching the disk on every tap.
  void _syncCompletion() {
    try {
      if (mounted) {
        final provider = Provider.of<ChecklistProvider>(context, listen: false);

        bool isSabahCompleted = _sabahAthkar.isNotEmpty && _sabahAthkar.every(
          (item) => (item['currentCount'] as int) >= (item['targetCount'] as int)
        );
        bool isMessaCompleted = _messaAthkar.isNotEmpty && _messaAthkar.every(
          (item) => (item['currentCount'] as int) >= (item['targetCount'] as int)
        );

        provider.setAthkarCompleted(0, isSabahCompleted);
        provider.setAthkarCompleted(1, isMessaCompleted);
      }
    } catch (e) {
      debugPrint("Error syncing athkar completion: $e");
    }
  }

  void _incrementZekr(Map<String, dynamic> item) {
    final targetCount = item['targetCount'] as int? ?? 1;
    final currentCount = item['currentCount'] as int? ?? 0;

    if (currentCount < targetCount) {
      setState(() {
        item['currentCount'] = currentCount + 1;
      });

      if (item['currentCount'] == targetCount) {
        HapticFeedback.mediumImpact();
      } else {
        HapticFeedback.lightImpact();
      }

      _syncCompletion();
      _scheduleSave();
    }
  }

  void _resetZekr(Map<String, dynamic> item) {
    if ((item['currentCount'] as int? ?? 0) > 0) {
      setState(() {
        item['currentCount'] = 0;
      });
      HapticFeedback.selectionClick();
      _syncCompletion();
      _scheduleSave();
    }
  }

  void _resetAllCurrentTab() {
    final String title = _selectedTab == 0 ? 'أذكار الصباح' : 'أذكار المساء';
    showDialog(
      context: context,
      builder: (context) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: Text(
            'إعادة تعيين التقدم',
            style: GoogleFonts.ibmPlexSansArabic(fontWeight: FontWeight.bold),
          ),
          content: Text(
            'هل أنت متأكد من إعادة تعيين جميع بطاقات $title لليوم؟',
            style: GoogleFonts.ibmPlexSansArabic(),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                'إلغاء',
                style: GoogleFonts.ibmPlexSansArabic(),
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                setState(() {
                  final activeList = _selectedTab == 0 ? _sabahAthkar : _messaAthkar;
                  for (var item in activeList) {
                    item['currentCount'] = 0;
                  }
                });
                HapticFeedback.mediumImpact();
                _syncCompletion();
                _scheduleSave();
              },
              child: Text(
                'إعادة تعيين',
                style: GoogleFonts.ibmPlexSansArabic(
                  color: Theme.of(context).colorScheme.error,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _scrollToIndex(int index) {
    final key = _itemKeys[index];
    if (key == null || key.currentContext == null) return;

    Scrollable.ensureVisible(
      key.currentContext!,
      duration: const Duration(milliseconds: 600),
      curve: Curves.easeInOutCubic,
      alignment: 0.0, // Align item to the top of the viewport
    );
    HapticFeedback.selectionClick();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            'الأذكار اليومية',
            style: GoogleFonts.ibmPlexSansArabic(
              fontWeight: FontWeight.w600,
            ),
          ),
          centerTitle: true,
          elevation: 0,
          backgroundColor: Colors.transparent,
          surfaceTintColor: Colors.transparent,
          actions: [
            if (!_isLoading)
              IconButton(
                icon: const Icon(Icons.cleaning_services_rounded),
                tooltip: 'إعادة تعيين التقدم للكل',
                onPressed: _resetAllCurrentTab,
              ),
          ],
        ),
        body: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : Column(
                children: [
                  // Tab Switcher Container
                  _buildTabSwitcher(),
                  
                  // Overall Progress Indicator
                  _buildOverallProgress(),
                  
                  const SizedBox(height: 8),

                  // Supplications List
                  Expanded(
                    child: _buildAthkarList(),
                  ),
                ],
              ),
        floatingActionButton: _isLoading ? null : _buildFloatingActionButton(),
      ),
    );
  }

  Widget _buildTabSwitcher() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHigh.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: Theme.of(context).colorScheme.outlineVariant.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: _buildTabButton(
              title: 'أذكار المساء',
              icon: Icons.nights_stay_rounded,
              isSelected: _selectedTab == 1,
              activeColor: Theme.of(context).colorScheme.primaryContainer, // Indigo
              onTap: () {
                setState(() {
                  _selectedTab = 1;
                  _itemKeys.clear();
                });
                HapticFeedback.selectionClick();
              },
            ),
          ),
          Expanded(
            child: _buildTabButton(
              title: 'أذكار الصباح',
              icon: Icons.wb_sunny_rounded,
              isSelected: _selectedTab == 0,
              activeColor: Theme.of(context).colorScheme.primaryContainer, // Indigo
              onTap: () {
                setState(() {
                  _selectedTab = 0;
                  _itemKeys.clear();
                });
                HapticFeedback.selectionClick();
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabButton({
    required String title,
    required IconData icon,
    required bool isSelected,
    required Color activeColor,
    required VoidCallback onTap,
  }) {
    final textTheme = Theme.of(context).textTheme;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected
              ? activeColor.withValues(alpha: 0.12)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? activeColor.withValues(alpha: 0.25) : Colors.transparent,
            width: 1.5,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 18,
              color: isSelected ? activeColor : Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            const SizedBox(width: 8),
            Text(
              title,
              style: textTheme.labelLarge?.copyWith(
                color: isSelected ? activeColor : Theme.of(context).colorScheme.onSurfaceVariant,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOverallProgress() {
    final activeList = _selectedTab == 0 ? _sabahAthkar : _messaAthkar;
    if (activeList.isEmpty) return const SizedBox.shrink();

    int totalCount = activeList.length;
    int completedCount = activeList.where(
      (item) => (item['currentCount'] as int) >= (item['targetCount'] as int)
    ).length;

    double progressPercent = totalCount > 0 ? (completedCount / totalCount) : 0;

    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'تمت قراءة $completedCount من $totalCount أذكار',
                style: textTheme.labelSmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              Text(
                '${(progressPercent * 100).round()}%',
                style: textTheme.labelSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.primaryContainer,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: progressPercent,
              minHeight: 6,
              backgroundColor: Theme.of(context).colorScheme.outlineVariant.withValues(alpha: 0.2),
              valueColor: AlwaysStoppedAnimation<Color>(Theme.of(context).colorScheme.primaryContainer),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAthkarList() {
    final activeList = _selectedTab == 0 ? _sabahAthkar : _messaAthkar;

    if (activeList.isEmpty) {
      return const Center(child: Text('لا توجد أذكار متاحة.'));
    }

    final textTheme = Theme.of(context).textTheme;

    return SingleChildScrollView(
      controller: _scrollController,
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 96), // Space at bottom for floating action button
      child: Column(
        children: List.generate(activeList.length, (index) {
          // Ensure each card has a unique GlobalKey for precise scrolling
          _itemKeys.putIfAbsent(index, () => GlobalKey());
          final item = activeList[index];
          final targetCount = item['targetCount'] as int? ?? 1;
          final currentCount = item['currentCount'] as int? ?? 0;
          final isDone = currentCount >= targetCount;

          // Custom borders and background for completed item
          final isDark = Theme.of(context).brightness == Brightness.dark;
          final borderDone = Border.all(
            color: isDark ? const Color(0xFF2E7D32).withValues(alpha: 0.6) : const Color(0xFF81C784).withValues(alpha: 0.6),
            width: 1.5,
          );
          final bgDone = isDark ? const Color(0xFF1B382B).withValues(alpha: 0.3) : const Color(0xFFE8F5E9).withValues(alpha: 0.5);

          return Padding(
            padding: EdgeInsets.only(bottom: index == activeList.length - 1 ? 0 : 16),
            child: Material(
              key: _itemKeys[index],
              color: Colors.transparent,
              child: GestureDetector(
                onTap: () => _incrementZekr(item),
                child: GlassCard(
                  padding: const EdgeInsets.all(20),
                  borderRadius: 24,
                  customColor: isDone ? bgDone : null,
                  customBorder: isDone ? borderDone : null,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Card Header
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: isDone
                                  ? (isDark ? const Color(0xFF2E7D32).withValues(alpha: 0.2) : const Color(0xFFC8E6C9))
                                  : Theme.of(context).colorScheme.surfaceContainerHighest,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              'الذكر ${index + 1} من ${activeList.length}',
                              style: textTheme.labelSmall?.copyWith(
                                color: isDone
                                    ? (isDark ? const Color(0xFF81C784) : const Color(0xFF2E7D32))
                                    : Theme.of(context).colorScheme.onSurfaceVariant,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          if (currentCount > 0)
                            IconButton(
                              icon: Icon(
                                Icons.refresh_rounded, 
                                size: 20,
                                color: Theme.of(context).colorScheme.onSurfaceVariant,
                              ),
                              tooltip: 'إعادة تعيين التقدم للذكر الحالي',
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(),
                              onPressed: () => _resetZekr(item),
                            ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      Text(
                        item['text'],
                        style: GoogleFonts.amiri(
                          height: 1.8,
                          fontSize: 22,
                          fontWeight: FontWeight.w500,
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                        textAlign: TextAlign.center,
                      ),

                      // Virtue (Bless) text box
                      if (item['bless'] != null && (item['bless'] as String).isNotEmpty) ...[
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.secondaryContainer.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: Theme.of(context).colorScheme.secondary.withValues(alpha: 0.15),
                              width: 1,
                            ),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(
                                Icons.info_outline_rounded,
                                size: 18,
                                color: Theme.of(context).colorScheme.secondary,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  item['bless'],
                                  style: textTheme.bodyMedium?.copyWith(
                                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                                    fontSize: 13.5,
                                    height: 1.6,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],

                      const SizedBox(height: 18),

                      // Circular Interactive Progress Indicator
                      Center(
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            SizedBox(
                              width: 76,
                              height: 76,
                              child: CircularProgressIndicator(
                                value: targetCount > 0 ? (currentCount / targetCount) : 0,
                                backgroundColor: Theme.of(context).colorScheme.outlineVariant.withValues(alpha: 0.2),
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  isDone
                                      ? (isDark ? const Color(0xFF81C784) : const Color(0xFF2E7D32))
                                      : (Theme.of(context).colorScheme.primaryContainer),
                                ),
                                strokeWidth: 4.5,
                              ),
                            ),
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 300),
                              width: 64,
                              height: 64,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: isDone
                                    ? (isDark ? const Color(0xFF2E7D32).withValues(alpha: 0.2) : const Color(0xFFE8F5E9))
                                    : Theme.of(context).colorScheme.surfaceContainerHigh,
                                boxShadow: isDone
                                    ? [
                                        BoxShadow(
                                          color: (isDark ? const Color(0xFF81C784) : const Color(0xFF2E7D32))
                                              .withValues(alpha: 0.25),
                                          blurRadius: 8,
                                          offset: const Offset(0, 2),
                                        )
                                      ]
                                    : [],
                              ),
                              alignment: Alignment.center,
                              child: isDone
                                  ? Icon(
                                      Icons.check_rounded,
                                      color: isDark ? const Color(0xFF81C784) : const Color(0xFF2E7D32),
                                      size: 30,
                                    )
                                  : Column(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          '$currentCount',
                                          style: textTheme.bodyLarge?.copyWith(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 18,
                                            color: Theme.of(context).colorScheme.onSurface,
                                          ),
                                        ),
                                        Text(
                                          'من $targetCount',
                                          style: textTheme.labelSmall?.copyWith(
                                            fontSize: 10.5,
                                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                                          ),
                                        ),
                                      ],
                                    ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget? _buildFloatingActionButton() {
    final activeList = _selectedTab == 0 ? _sabahAthkar : _messaAthkar;
    if (activeList.isEmpty) return null;

    int nextUncompletedIndex = activeList.indexWhere(
      (item) => (item['currentCount'] as int) < (item['targetCount'] as int)
    );

    if (nextUncompletedIndex == -1) {
      // All items completed
      return FloatingActionButton.extended(
        onPressed: () {
          HapticFeedback.mediumImpact();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('تقبل الله طاعاتكم وغفر ذنوبكم! 🎉', textAlign: TextAlign.right),
              behavior: SnackBarBehavior.floating,
            ),
          );
        },
        backgroundColor: const Color(0xFF2E7D32),
        icon: const Icon(Icons.check_circle_outline_rounded, color: Colors.white),
        label: Text(
          'أكملت الأذكار! تقبل الله',
          style: GoogleFonts.ibmPlexSansArabic(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      );
    }


    return FloatingActionButton.extended(
      onPressed: () => _scrollToIndex(nextUncompletedIndex),
      backgroundColor: Theme.of(context).colorScheme.primaryContainer,
      icon: const Icon(Icons.arrow_downward_rounded, color: Colors.white),
      label: Text(
        'الذكر التالي غير المقروء',
        style: GoogleFonts.ibmPlexSansArabic(
          color: Colors.white,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
