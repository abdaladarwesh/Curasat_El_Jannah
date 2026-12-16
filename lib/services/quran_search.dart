import 'package:qcf_quran_plus/qcf_quran_plus.dart' show quarters;
import 'package:quran/quran.dart' show getJuzNumber, searchWords;

/// Number of results the search list shows at once.
const int kSearchResultLimit = 60;

/// Full text search over the ayah text with the juz and hizb filters applied.
///
/// Runs in a background isolate (see `compute` at the call site): it walks all
/// 6,236 ayahs, which is far too much work for the frame thread.
Map<String, dynamic> searchAyahs(Map<String, dynamic> args) {
  final query = (args['query'] as String).trim();
  final juzFilter = args['juz'] as int?;
  final hizbFilter = args['hizb'] as int?;
  final limit = (args['limit'] as int?) ?? kSearchResultLimit;

  final raw = searchWords(query);
  final total = raw['occurences'] as int? ?? 0;
  final results = <Map<String, int>>[];

  for (final item in (raw['result'] as List)) {
    final surah = item['surah'] as int;
    final verse = item['verse'] as int;
    final juz = getJuzNumber(surah, verse);
    final hizb = hizbOfAyah(surah, verse);
    if (juzFilter != null && juz != juzFilter) continue;
    if (hizbFilter != null && hizb != hizbFilter) continue;
    results.add({'surah': surah, 'verse': verse, 'juz': juz, 'hizb': hizb});
    if (results.length >= limit) break;
  }

  return {
    'total': total,
    'shown': results.length,
    'result': results,
  };
}

/// The hizb (1 to 60) an ayah falls in, from the rub' al-hizb boundaries in
/// the qcf_quran_plus package.
int hizbOfAyah(int surahNumber, int verseNumber) {
  var quarter = 1;
  for (var i = 0; i < quarters.length; i++) {
    final entry = quarters[i] as Map;
    final surah = entry['surah'] as int;
    final ayah = entry['ayah'] as int;
    final startsBefore = surah < surahNumber ||
        (surah == surahNumber && ayah <= verseNumber);
    if (startsBefore) {
      quarter = i + 1;
    } else {
      break;
    }
  }
  return ((quarter - 1) ~/ 4) + 1;
}
