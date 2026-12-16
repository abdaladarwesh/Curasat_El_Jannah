import 'dart:async';
import 'dart:convert';
import 'package:curasat_eljana/screens/quran_page.dart';
import 'package:flutter/foundation.dart';
import 'package:easy_container/easy_container.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:quran/quran.dart';
import 'package:curasat_eljana/services/quran_search.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:string_validator/string_validator.dart';

class MushafScreen extends StatefulWidget {
  const MushafScreen({super.key});

  @override
  State<MushafScreen> createState() => _MushafScreenState();
}

class _MushafScreenState extends State<MushafScreen> {
  final TextEditingController _textEditingController = TextEditingController();
  dynamic widgejsonData;
  dynamic quarterjsonData;
  bool isLoading = true;
  String? loadError;
  bool _resumeChecked = false;
  int? _juzFilter;
  int? _hizbFilter;
  dynamic filterdData;
  String searchQuery = "";
  List pageNumbers = [];
  var ayahFilterd;
  Timer? _searchDebounce;

  @override
  void initState() {
    super.initState();
    loadJsonAsset();
    _resumeLastPage();
  }

  /// Opens the page he stopped on straight away, so the mushaf tab shows the
  /// mushaf instead of a spinner and a list.
  Future<void> _resumeLastPage() async {
    final prefs = await SharedPreferences.getInstance();
    final lastPage = prefs.getInt('mushaf_last_page');
    if (!mounted) return;
    setState(() {
      _resumeChecked = true;
    });
    if (lastPage == null) return;
    _openPage(lastPage);
  }

  void _openPage(int pageNumber) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => QuranViewPage(
          shouldHighlightText: false,
          highlightVerse: "",
          jsonData: widgejsonData,
          pageNumber: pageNumber,
        ),
      ),
    );
  }

  String stringToArabicIndicNumbers(String input) {
    const englishDigits = ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9'];
    const arabicIndicDigits = [
      '٠', // 0
      '١', // 1
      '٢', // 2
      '٣', // 3
      '٤', // 4
      '٥', // 5
      '٦', // 6
      '٧', // 7
      '٨', // 8
      '٩', // 9
    ];

    for (int i = 0; i < englishDigits.length; i++) {
      input = input.replaceAll(englishDigits[i], arabicIndicDigits[i]);
    }

    return input;
  }

  Future<void> loadJsonAsset() async {
    if (loadError != null && mounted) {
      setState(() {
        loadError = null;
        isLoading = true;
      });
    }
    try {
      final String jsonString = await rootBundle.loadString(
        'assets/json/surahs.json',
      );
      var data = jsonDecode(jsonString);
      final String jsonString2 = await rootBundle.loadString(
        'assets/json/quarters.json',
      );
      var data2 = jsonDecode(jsonString2);
      if (mounted) {
        setState(() {
          widgejsonData = data;
          quarterjsonData = data2;
          isLoading = false;
          filterdData = data;
        });
      }
    } catch (e) {
      debugPrint("Error loading quran json: $e");
      if (mounted) {
        setState(() {
          loadError = 'تعذر تحميل بيانات المصحف.';
          isLoading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _textEditingController.dispose();
    super.dispose();
  }

  /// The ayah scan walks the whole Quran, so it runs in a background isolate
  /// and only after the typing pauses. Before this it ran on the main isolate
  /// inside setState on every keystroke.
  void _onSearchChanged(String value) {
    _searchDebounce?.cancel();

    if (value.isEmpty) {
      setState(() {
        searchQuery = '';
        filterdData = widgejsonData;
        pageNumbers.clear();
        ayahFilterd = null;
      });
      return;
    }

    setState(() {
      searchQuery = value;
      pageNumbers.clear();
      if (isInt(value) && toInt(value) > 0 && toInt(value) < 605) {
        pageNumbers.add(toInt(value));
      }
    });

    if (value.length < 2 && !value.contains(' ')) return;

    _searchDebounce = Timer(const Duration(milliseconds: 250), () async {
      final result = await compute(searchAyahs, {
        'query': value,
        'juz': _juzFilter,
        'hizb': _hizbFilter,
      });
      if (!mounted || searchQuery != value) return;
      final asNumber = int.tryParse(value);
      setState(() {
        ayahFilterd = result;
        filterdData = widgejsonData.where((sura) {
          final number = sura['number'] as int;
          if (asNumber != null && number == asNumber) return true;
          return getSurahNameArabic(number).contains(value);
        }).toList();
      });
    });
  }

  // A helper method to keep your code clean and reusable for the dividers
  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          const Expanded(child: Divider(thickness: 1, color: Colors.grey)),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          const Expanded(child: Divider(thickness: 1, color: Colors.grey)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!_resumeChecked) {
      // No spinner: the resumed page is pushed on the next frame.
      return const Scaffold(body: SizedBox.shrink());
    }

    if (isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (loadError != null) {
      return Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(loadError!, textAlign: TextAlign.center),
                const SizedBox(height: 12),
                TextButton(
                  onPressed: loadJsonAsset,
                  child: const Text('إعادة المحاولة'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // 1. SEARCH BAR (Fixed at the top)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 5, 16, 8),
              child: TextField(
                controller: _textEditingController,
                textDirection: TextDirection.rtl,
                onChanged: _onSearchChanged,
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: "ابحث",
                  hintStyle: const TextStyle(color: Colors.grey),
                  prefixIcon: const Icon(Icons.search, color: Colors.grey),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  filled: true,
                  fillColor: Colors.grey[200],
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                  suffixIcon: GestureDetector(
                    onTap: () {
                      _textEditingController.clear();
                      setState(() {
                        searchQuery = "";
                        filterdData = widgejsonData;
                        pageNumbers.clear();
                        ayahFilterd = null;
                      });
                    },
                    child: const Icon(Icons.close),
                  ),
                ),
              ),
            ),

            // Filters: juz and hizb
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Directionality(
                textDirection: TextDirection.rtl,
                child: Row(
                  children: [
                    Expanded(
                      child: DropdownMenu<int>(
                        key: ValueKey('juz_$_juzFilter'),
                        expandedInsets: EdgeInsets.zero,
                        menuHeight: 280,
                        label: const Text('الجزء'),
                        initialSelection: _juzFilter ?? 0,
                        onSelected: (value) {
                          setState(() {
                            _juzFilter = (value == null || value == 0) ? null : value;
                          });
                          _onSearchChanged(searchQuery);
                        },
                        dropdownMenuEntries: [
                          const DropdownMenuEntry<int>(value: 0, label: 'الكل'),
                          for (var juz = 1; juz <= 30; juz++)
                            DropdownMenuEntry<int>(value: juz, label: '$juz'),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: DropdownMenu<int>(
                        key: ValueKey('hizb_$_hizbFilter'),
                        expandedInsets: EdgeInsets.zero,
                        menuHeight: 280,
                        label: const Text('الحزب'),
                        initialSelection: _hizbFilter ?? 0,
                        onSelected: (value) {
                          setState(() {
                            _hizbFilter = (value == null || value == 0) ? null : value;
                          });
                          _onSearchChanged(searchQuery);
                        },
                        dropdownMenuEntries: [
                          const DropdownMenuEntry<int>(value: 0, label: 'الكل'),
                          for (var hizb = 1; hizb <= 60; hizb++)
                            DropdownMenuEntry<int>(value: hizb, label: '$hizb'),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // 2. SCROLLABLE CONTENT (Everything scrolls together)
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    // --- PAGES SECTION ---
                    if (pageNumbers.isNotEmpty) ...[
                      _buildSectionHeader("صفحة"),
                      ListView.separated(
                        physics: const NeverScrollableScrollPhysics(),
                        shrinkWrap: true,
                        itemCount: pageNumbers.length,
                        itemBuilder: (context, index) {
                          return Directionality(
                            textDirection: TextDirection.rtl,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                              ),
                              child: Card(
                                elevation: 0,
                                child: ListTile(
                                  leading: const Icon(Icons.book),
                                  title: Text(
                                    getSurahNameArabic(
                                      getPageData(
                                        pageNumbers[index],
                                      )[0]['surah'],
                                    ),
                                  ),
                                  subtitle: Text(
                                    'صفحة: ${stringToArabicIndicNumbers(pageNumbers[index].toString())}',
                                  ),
                                  onTap: () => _openPage(pageNumbers[index]),
                                ),
                              ),
                            ),
                          );
                        },
                        separatorBuilder: (context, index) =>
                            const SizedBox(height: 4),
                      ),
                    ],

                    // --- SURAHS SECTION ---
                    if (filterdData != null && filterdData.isNotEmpty) ...[
                      // Only show the "Surahs" title if we are actively searching
                      if (searchQuery.isNotEmpty) _buildSectionHeader("سور"),

                      ListView.separated(
                        physics: const NeverScrollableScrollPhysics(),
                        shrinkWrap: true,
                        itemCount: filterdData.length,
                        itemBuilder: (context, index) {
                          int surahNumber = filterdData[index]['number'];
                          int ayahCount = getVerseCount(surahNumber);

                          return Directionality(
                            textDirection: TextDirection.rtl,
                            child: ListTile(
                              leading: CircleAvatar(
                                child: Text(
                                  stringToArabicIndicNumbers(
                                    surahNumber.toString(),
                                  ),
                                ),
                              ),
                              title: Text(filterdData[index]['name']),
                              subtitle: Text(
                                'عدد الايات: ${stringToArabicIndicNumbers(ayahCount.toString())}',
                              ),
                            onTap: () async {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => QuranViewPage(
                                    shouldHighlightText: false,
                                    highlightVerse: "",
                                    jsonData: widgejsonData,
                                    pageNumber: getPageNumber(surahNumber, 1),
                                  ),
                                ),
                              );
                            },
                            ),
                          );
                        },
                        separatorBuilder: (context, index) {
                          return const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 16),
                            child: Divider(color: Color.fromARGB(45, 0, 0, 0)),
                          );
                        },
                      ),
                    ],

                    // --- AYAHS SECTION ---
                    if (ayahFilterd != null &&
                        (ayahFilterd['total'] as int? ?? 0) > 0) ...[
                      _buildSectionHeader(
                        "آيات (${ayahFilterd['shown']} من ${ayahFilterd['total']})",
                      ),
                      ListView.separated(
                        physics: const NeverScrollableScrollPhysics(),
                        shrinkWrap: true,
                        itemCount: (ayahFilterd['result'] as List).length,
                        itemBuilder: (context, index) {
                          final ayahResult =
                              (ayahFilterd['result'] as List)[index]
                                  as Map<String, int>;
                          final surahNumber = ayahResult['surah'] as int;
                          final verseNumber = ayahResult['verse'] as int;
                          return Directionality(
                            textDirection: TextDirection.rtl,
                            child: ListTile(
                              leading: const CircleAvatar(
                                child: Icon(Icons.format_quote),
                              ),
                              title: Text(
                                "سورة ${getSurahNameArabic(surahNumber)} - آية $verseNumber",
                              ),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    getVerse(surahNumber, verseNumber),
                                  ),
                                  const SizedBox(height: 6),
                                  Wrap(
                                    spacing: 6,
                                    runSpacing: 6,
                                    children: [
                                      _SearchChip(
                                        label: 'الجزء ${ayahResult['juz']}',
                                      ),
                                      _SearchChip(
                                        label: 'الحزب ${ayahResult['hizb']}',
                                      ),
                                      _SearchChip(
                                        label: 'صفحة ${getPageNumber(surahNumber, verseNumber)}',
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              onTap: () => _openPage(
                                getPageNumber(surahNumber, verseNumber),
                              ),
                            ),
                          );
                        },
                        separatorBuilder: (context, index) {
                          return const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 16),
                            child: Divider(color: Color.fromARGB(45, 0, 0, 0)),
                          );
                        },
                      ),
                      const SizedBox(height: 20), // Bottom padding
                    ],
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


/// A small pill for the juz, hizb and page of a search result.
class _SearchChip extends StatelessWidget {
  final String label;

  const _SearchChip({required this.label});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: colorScheme.secondaryContainer.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: colorScheme.secondary.withValues(alpha: 0.25),
        ),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: colorScheme.onSurface,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
