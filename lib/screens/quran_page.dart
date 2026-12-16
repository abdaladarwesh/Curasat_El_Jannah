import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:qcf_quran_plus/qcf_quran_plus.dart';
import 'package:quran/quran.dart' as quran;
import 'package:curasat_eljana/widgets/basmallah.dart';
import 'package:curasat_eljana/widgets/header_widget.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import '../theme/mushaf_page_palette.dart';

class QuranViewPage extends StatefulWidget {
  final int pageNumber;
  final dynamic jsonData;
  final bool shouldHighlightText;
  final dynamic highlightVerse;

  const QuranViewPage({
    Key? key,
    required this.pageNumber,
    required this.jsonData,
    required this.shouldHighlightText,
    required this.highlightVerse,
  }) : super(key: key);

  @override
  State<QuranViewPage> createState() => _QuranViewPageState();
}

class _QuranViewPageState extends State<QuranViewPage> {
  late PageController _pageController;
  int index = 0;
  bool _dockVisible = false;
  Offset? _pointerDown;

  @override
  void initState() {
    super.initState();
    index = widget.pageNumber;
    _pageController = PageController(initialPage: index - 1);

    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    WakelockPlus.enable();
    _rememberPage(index);
  }

  /// Keeps the page he stopped on, so the mushaf opens straight back into it.
  Future<void> _rememberPage(int pageNumber) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('mushaf_last_page', pageNumber);
  }

  @override
  void dispose() {
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    WakelockPlus.disable();
    _pageController.dispose();
    super.dispose();
  }

  void _onPointerDown(PointerDownEvent event) {
    _pointerDown = event.position;
  }

  void _onPointerUp(PointerUpEvent event) {
    final start = _pointerDown;
    _pointerDown = null;
    if (start == null) return;
    // A swipe is a page turn, not a tap on the page.
    if ((event.position - start).distance > 12) return;
    setState(() => _dockVisible = !_dockVisible);
  }

  void _goToPage(int pageNumber) {
    if (pageNumber < 1 || pageNumber > 604) return;
    _pageController.animateToPage(
      pageNumber - 1,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeInOut,
    );
  }

  /// The juz the current page starts in, from the local page data.
  int? get _currentJuz {
    try {
      final first = quran.getPageData(index).first;
      return quran.getJuzNumber(first['surah'] as int, first['start'] as int);
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    // One decision for the whole page: surface and ink always flip together.
    final palette = MushafPagePalette.of(context);

    return Scaffold(
      backgroundColor: palette.surface,
      body: Stack(
        children: [
          Positioned.fill(
            child: Listener(
              onPointerDown: _onPointerDown,
              onPointerUp: _onPointerUp,
              child: Padding(
                padding: const EdgeInsets.only(top: 70.0, bottom: 0.0),
                child: QuranPageView(
          
          pageController: _pageController,
          onTap: (surahNumber, verseNumber, wordIndex, word) {
            // Handle tap here
            debugPrint('Tapped on Ayah: Surah $surahNumber, Ayah $verseNumber, Word Index $wordIndex, Text: $word');
          },
          
          isDarkMode: palette.isDark,
          isTajweed: false,
          highlights: const [], // Implement highlights logic here if needed
          pageBackgroundColor: palette.surface,
          surahHeaderBuilder: (context, surahNumber) {
            return HeaderWidget(surahNumber: surahNumber);
          },
          basmallahBuilder: (context, surahNumber) {
            return Basmallah(index: 0, inkColor: palette.ink);
          },
          onPageChanged: (pageNumber) {
            setState(() {
              index = pageNumber;
            });
            _rememberPage(pageNumber);
          },
          onLongPress: (surahNumber, verseNumber, details) {
            debugPrint("Long pressed Surah: $surahNumber, Verse: $verseNumber");
          },
                ),
              ),
            ),
          ),
          Positioned(
            left: 16,
            right: 16,
            bottom: 16,
            child: IgnorePointer(
              ignoring: !_dockVisible,
              child: AnimatedSlide(
                offset: _dockVisible ? Offset.zero : const Offset(0, 1.4),
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOut,
                child: AnimatedOpacity(
                  opacity: _dockVisible ? 1 : 0,
                  duration: const Duration(milliseconds: 220),
                  child: _buildDock(context, palette),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDock(BuildContext context, MushafPagePalette palette) {
    final juz = _currentJuz;
    final ink = palette.ink;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: palette.surface.withValues(alpha: 0.96),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: ink.withValues(alpha: 0.18)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: palette.isDark ? 0.4 : 0.12),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            tooltip: 'الصفحة السابقة',
            onPressed: () => _goToPage(index - 1),
            icon: Icon(Icons.chevron_right, color: ink),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'صفحة $index',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: ink,
                ),
              ),
              if (juz != null)
                Text(
                  'الجزء $juz',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: ink.withValues(alpha: 0.7),
                  ),
                ),
            ],
          ),
          IconButton(
            tooltip: 'الصفحة التالية',
            onPressed: () => _goToPage(index + 1),
            icon: Icon(Icons.chevron_left, color: ink),
          ),
          IconButton(
            tooltip: 'إغلاق',
            onPressed: () => setState(() => _dockVisible = false),
            icon: Icon(Icons.keyboard_arrow_down, color: ink),
          ),
        ],
      ),
    );
  }
}
