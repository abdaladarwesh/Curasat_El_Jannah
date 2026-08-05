import 'package:flutter/material.dart';
import 'package:quran/quran.dart' as quran;

class MushafSearchDelegate extends SearchDelegate<Map<String, dynamic>?> {
  @override
  String get searchFieldLabel => 'ابحث عن سورة أو كلمة...';

  @override
  List<Widget>? buildActions(BuildContext context) {
    return [
      if (query.isNotEmpty)
        IconButton(
          icon: const Icon(Icons.clear),
          onPressed: () {
            query = '';
            showSuggestions(context);
          },
        )
    ];
  }

  @override
  Widget? buildLeading(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.arrow_back),
      onPressed: () {
        close(context, null);
      },
    );
  }

  @override
  Widget buildResults(BuildContext context) {
    if (query.isEmpty) {
      return const SizedBox.shrink();
    }

    final results = _performSearch(query);

    if (results.isEmpty) {
      return const Center(
        child: Text("لا توجد نتائج", style: TextStyle(fontFamily: 'Amiri', fontSize: 18)),
      );
    }

    return ListView.builder(
      itemCount: results.length,
      itemBuilder: (context, index) {
        final item = results[index];
        final isSurah = item['type'] == 'surah';

        return ListTile(
          leading: Icon(isSurah ? Icons.book : Icons.text_snippet),
          title: Text(
            isSurah ? "سورة ${item['name']}" : item['text'],
            style: const TextStyle(fontFamily: 'Amiri', fontSize: 18),
            textDirection: TextDirection.rtl,
          ),
          subtitle: isSurah
              ? Text("صفحة ${item['page']}", textDirection: TextDirection.rtl)
              : Text("سورة ${item['surahName']} - آية ${item['verse']}", textDirection: TextDirection.rtl),
          onTap: () {
            close(context, item);
          },
        );
      },
    );
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    if (query.isEmpty) {
      return const Center(
        child: Text(
          "اكتب للبحث عن سورة أو كلمة في القرآن",
          style: TextStyle(fontFamily: 'Amiri', fontSize: 16),
        ),
      );
    }
    return buildResults(context);
  }

  List<Map<String, dynamic>> _performSearch(String query) {
    List<Map<String, dynamic>> results = [];
    final lowerQuery = query.toLowerCase();

    // 1. Search for Surah names
    for (int i = 1; i <= 114; i++) {
      final surahName = quran.getSurahNameArabic(i);
      if (surahName.contains(lowerQuery)) {
        results.add({
          'type': 'surah',
          'name': surahName,
          'page': quran.getPageNumber(i, 1),
          'surahNumber': i,
        });
      }
    }

    // 2. Search for words in Verses
    for (int i = 1; i <= 114; i++) {
      int verseCount = quran.getVerseCount(i);
      for (int j = 1; j <= verseCount; j++) {
        final verseText = quran.getVerse(i, j, verseEndSymbol: false);
        if (verseText.contains(lowerQuery)) {
          results.add({
            'type': 'verse',
            'surahName': quran.getSurahNameArabic(i),
            'verse': j,
            'text': verseText,
            'page': quran.getPageNumber(i, j),
            'surahNumber': i,
          });
          // Limit results to avoid hanging the UI
          if (results.length > 50) return results;
        }
      }
    }

    return results;
  }
}
