import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:qcf_quran_plus/qcf_quran_plus.dart';
import 'package:curasat_eljana/widgets/basmallah.dart';
import 'package:curasat_eljana/widgets/header_widget.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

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

  @override
  void initState() {
    super.initState();
    index = widget.pageNumber;
    _pageController = PageController(initialPage: index - 1);

    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    WakelockPlus.enable();
  }

  @override
  void dispose() {
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    WakelockPlus.disable();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffFFFCE7),
      body: Padding(
        padding: const EdgeInsets.only(top: 70.0, bottom: 0.0),
        child: QuranPageView(
          
          pageController: _pageController,
          onTap: (surahNumber, verseNumber, wordIndex, word) {
            // Handle tap here
            debugPrint('Tapped on Ayah: Surah $surahNumber, Ayah $verseNumber, Word Index $wordIndex, Text: $word');
          },
          
          isDarkMode: Theme.of(context).brightness == Brightness.dark,
          isTajweed: false,
          highlights: const [], // Implement highlights logic here if needed
          pageBackgroundColor: const Color(0xffFFFCE7),
          surahHeaderBuilder: (context, surahNumber) {
            return HeaderWidget(surahNumber: surahNumber);
          },
          basmallahBuilder: (context, surahNumber) {
            return Basmallah(index: 0);
          },
          onPageChanged: (pageNumber) {
            setState(() {
              index = pageNumber;
            });
          },
          onLongPress: (surahNumber, verseNumber, details) {
            debugPrint("Long pressed Surah: $surahNumber, Verse: $verseNumber");
          },
        ),
      ),
    );
  }
}
