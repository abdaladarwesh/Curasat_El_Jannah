import 'package:flutter/material.dart';
import 'package:qcf_quran_lite/qcf_quran_lite.dart';
import 'package:provider/provider.dart';
import 'package:quran/quran.dart' as quran;
import '../providers/ui_state_provider.dart';
import 'mushaf_search_delegate.dart';

class MushafScreen extends StatefulWidget {
  const MushafScreen({super.key});

  @override
  State<MushafScreen> createState() => _MushafScreenState();
}

class _MushafScreenState extends State<MushafScreen> {
  final PageController _controller = PageController(initialPage: 0);
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final List<HighlightVerse> _activeHighlights = [];
  int _currentPage = 1;

  @override
  void initState() {
    super.initState();
    // Assuming page 1 is default
    _currentPage = 1;
  }

  @override
  Widget build(BuildContext context) {
    final uiState = context.watch<UiStateProvider>();

    int surah = 1;
    int juz = 1;
    try {
      final pageData = quran.getPageData(_currentPage);
      if (pageData.isNotEmpty) {
        surah = pageData.first['surah'] as int;
        int firstVerse = pageData.first['start'] as int;
        juz = quran.getJuzNumber(surah, firstVerse);
      }
    } catch (e) {
      debugPrint("Error fetching page data: $e");
    }

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        key: _scaffoldKey,
        body: Stack(
          children: [
            SafeArea(
              child: GestureDetector(
                onTap: () {
                  uiState.toggleOverlays();
                },
                child: QuranPageView(
                  pageController: _controller,
                  highlights: _activeHighlights,
                  ayahStyle: _currentPage <= 2 ?  QuranTextStyles.hafsStyle(height: 1.9, ) : QuranTextStyles.hafsStyle(height: 2, fontSize: 300),
                  onTap: (surah, verse) {
                    uiState.toggleOverlays();
                  },
                  onPageChanged: (pageNumber) {
                    setState(() {
                      _currentPage = pageNumber;
                    });
                  },
                  onLongPress: (surahNumber, verseNumber) {
                    // Handle verse selection or tafsir if needed in the future
                  },
                ),
              ),
            ),
            // Header
            AnimatedPositioned(
              duration: const Duration(milliseconds: 300),
              top: uiState.showOverlays ? 0 : -100,
              left: 0,
              right: 0,
              curve: Curves.easeInOut,
              child: Container(
                padding: EdgeInsets.only(
                  top: MediaQuery.of(context).padding.top + 8,
                  bottom: 12,
                  left: 16,
                  right: 16,
                ),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface.withValues(alpha: 0.95),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Right side: Surah & Juz
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "سورة ${quran.getSurahNameArabic(surah)}",
                          style: TextStyle(
                            fontFamily: 'Amiri',
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Theme.of(context).colorScheme.onSurface,
                          ),
                        ),
                        Text(
                          "الجزء $juz",
                          style: TextStyle(
                            fontFamily: 'Amiri',
                            fontSize: 14,
                            color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
                          ),
                        ),
                      ],
                    ),
                    // Center: Page number
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.primaryContainer.withValues(alpha: 0.3),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        "ص $_currentPage",
                        style: TextStyle(
                          fontFamily: 'Amiri',
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).colorScheme.onPrimaryContainer,
                        ),
                      ),
                    ),
                    // Left side: Search
                    IconButton(
                      icon: const Icon(Icons.search),
                      color: Theme.of(context).colorScheme.primary,
                      onPressed: () {
                        showSearch(
                          context: context,
                          delegate: MushafSearchDelegate(),
                        ).then((result) {
                          if (result != null && result is Map<String, dynamic>) {
                            int targetPage = result['page'] as int;
                            _controller.jumpToPage(targetPage - 1); // jumpToPage usually expects 0-indexed if using normal PageController, but QuranPageView might handle it differently.
                          }
                        });
                      },
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
