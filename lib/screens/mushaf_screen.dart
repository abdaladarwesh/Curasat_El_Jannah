import 'dart:async';
import 'dart:convert';
import 'package:curasat_eljana/screens/quran_page.dart';
import 'package:flutter/foundation.dart';
import 'package:easy_container/easy_container.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:quran/quran.dart';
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
  dynamic filterdData;
  String searchQuery = "";
  List pageNumbers = [];
  var ayahFilterd;
  Timer? _searchDebounce;

  @override
  void initState() {
    super.initState();
    loadJsonAsset();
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
      final result = await compute(searchWords, value);
      if (!mounted || searchQuery != value) return;
      setState(() {
        ayahFilterd = result;
        filterdData = widgejsonData.where((sura) {
          return getSurahNameArabic(sura['number']).contains(value);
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
                                  onTap: () {
                                    debugPrint('Tapped page ${pageNumbers[index]}');
                                  },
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
                        ayahFilterd['occurences'] > 0) ...[
                      _buildSectionHeader("آيات"),
                      ListView.separated(
                        physics: const NeverScrollableScrollPhysics(),
                        shrinkWrap: true,
                        itemCount: ayahFilterd['occurences'] > 10
                            ? 10
                            : ayahFilterd['occurences'],
                        itemBuilder: (context, index) {
                          var ayahResult = ayahFilterd['result'][index];
                          return Directionality(
                            textDirection: TextDirection.rtl,
                            child: ListTile(
                              leading: const CircleAvatar(
                                child: Icon(Icons.format_quote),
                              ),
                              title: Text(
                                "سورة ${getSurahNameArabic(ayahResult['surah'])}",
                              ),
                              subtitle: Text(
                                getVerse(
                                  ayahResult['surah'],
                                  ayahResult['verse'],
                                ),
                              ),
                              onTap: () {
                                debugPrint('Tapped Ayah');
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
