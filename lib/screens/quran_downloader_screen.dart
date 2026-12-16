import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:ffmpeg_kit_flutter_new/ffmpeg_kit.dart';
import 'package:ffmpeg_kit_flutter_new/return_code.dart';
import 'package:just_audio/just_audio.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:quran/quran.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/ayah_download_worker.dart';
import '../models/reciter.dart';
import '../widgets/glass_card.dart';

class QuranDownloaderScreen extends StatefulWidget {
  const QuranDownloaderScreen({super.key});

  @override
  State<QuranDownloaderScreen> createState() => _QuranDownloaderScreenState();
}

class _QuranDownloaderScreenState extends State<QuranDownloaderScreen> {
  static const List<String> surahNames = [
    "الفاتحة", "البقرة", "آل عمران", "النساء", "المائدة", "الأنعام", "الأعراف", "الأنفال", "التوبة", "يونس",
    "هود", "يوسف", "الرعد", "إبراهيم", "الحجر", "النحل", "الإسراء", "الكهف", "مريم", "طه",
    "الأنبياء", "الحج", "المؤمنون", "النور", "الفرقان", "الشعراء", "النمل", "القصص", "العنكبوت", "الروم",
    "لقمان", "السجدة", "الأحزاب", "سبأ", "فاطر", "يس", "الصافات", "ص", "الزمر", "غافر",
    "فصلت", "الشورى", "الزخرف", "الدخان", "الجاثية", "الأحقاف", "محمد", "الفتح", "الحجرات", "ق",
    "الذاريات", "الطور", "النجم", "القمر", "الرحمن", "الواقعة", "الحديد", "المجادلة", "الحشر", "الممتحنة",
    "الصف", "الجمعة", "المنافقون", "التغابن", "الطلاق", "التحريم", "الملك", "القلم", "الحاقة", "المعارج",
    "نوح", "الجن", "المزمل", "المدثر", "القيامة", "الإنسان", "المرسلات", "النبأ", "النازعات", "عبس",
    "التكوير", "الانفطار", "المطففين", "الانشقاق", "البروج", "الطارق", "الأعلى", "الغاشية", "الفجر", "البلد",
    "الشمس", "الليل", "الضحى", "الشرح", "التين", "العلق", "القدر", "البينة", "الزلزلة", "العاديات",
    "القارعة", "التكاثر", "العصر", "الهمزة", "الفيل", "قريش", "الماعون", "الكوثر", "الكافرون", "النصر",
    "المسد", "الإخلاص", "الفلق", "الناس"
  ];

  bool _isPageMode = true;
  int? _selectedSurahNumber;
  int? _pageModeSurah;
  int? _pageInSurah;
  final TextEditingController _startAyahController = TextEditingController();
  final TextEditingController _endAyahController = TextEditingController();
  final TextEditingController _pageController = TextEditingController();
  bool _isDownloading = false;
  bool _isPaused = false;
  AyahDownloadWorker? _downloadWorker;
  double _progress = 0.0;
  String _statusText = "Ready to download";

  String _reciterFolder = kDefaultReciterFolder;

  final AudioPlayer _audioPlayer = AudioPlayer();
  final List<StreamSubscription<dynamic>> _playerSubscriptions = [];
  bool _isPlaying = false;
  bool _isRepeat = false;
  Duration _duration = Duration.zero;
  Duration _position = Duration.zero;
  String? _currentAudioPath;
  String _currentAudioTitle = 'تلاوة القرآن';
  String _currentAudioSubtitle = '';
  List<Map<String, dynamic>> _downloadedPages = [];

  @override
  void initState() {
    super.initState();
    _loadReciter();
    _loadDownloadedPages();
    _playerSubscriptions.add(
      _audioPlayer.playerStateStream.listen((state) {
        if (mounted) {
          setState(() {
            _isPlaying = state.playing;
          });
        }
      }),
    );
    _playerSubscriptions.add(
      _audioPlayer.durationStream.listen((newDuration) {
        if (mounted) {
          setState(() {
            _duration = newDuration ?? Duration.zero;
          });
        }
      }),
    );
    _playerSubscriptions.add(
      _audioPlayer.positionStream.listen((newPosition) {
        if (mounted) {
          setState(() {
            _position = newPosition;
          });
        }
      }),
    );
  }

  @override
  void dispose() {
    _downloadWorker?.cancel();
    for (final subscription in _playerSubscriptions) {
      subscription.cancel();
    }
    _playerSubscriptions.clear();
    _pageController.dispose();
    _startAyahController.dispose();
    _endAyahController.dispose();
    _audioPlayer.dispose();
    super.dispose();
  }

  /// The mushaf pages that hold the selected surah, each labelled with the ayah
  /// range of that surah on the page, so the page can be picked by surah
  /// instead of by mushaf page number.
  List<DropdownMenuEntry<int>> _pagesOfSelectedSurah() {
    final surah = _pageModeSurah;
    if (surah == null) return const [];
    final entries = <DropdownMenuEntry<int>>[];
    var position = 0;
    for (final page in getSurahPages(surah)) {
      position++;
      final onPage = getPageData(
        page,
      ).where((entry) => entry['surah'] == surah).toList();
      final start = onPage.first['start'] as int;
      final end = onPage.last['end'] as int;
      entries.add(
        DropdownMenuEntry<int>(
          value: page,
          label: 'صفحة $position (آية $start إلى $end)',
        ),
      );
    }
    return entries;
  }

  Future<void> _loadReciter() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    final reciter = reciterForFolder(prefs.getString('reciter_folder'));
    if (reciter.folder != _reciterFolder) {
      setState(() => _reciterFolder = reciter.folder);
    }
  }

  Future<void> _setReciter(String folder) async {
    if (folder == _reciterFolder) return;
    setState(() => _reciterFolder = folder);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('reciter_folder', folder);
  }

  /// The default reciter keeps the flat `ayah_cache/` folder that earlier
  /// versions wrote, so audio already on disk is still found and never
  /// downloaded again. Every other reciter gets its own subfolder, so
  /// switching reciter never plays another reciter's audio.
  String _cacheDirFor(String basePath) {
    return _reciterFolder == kDefaultReciterFolder
        ? basePath
        : '$basePath/$_reciterFolder';
  }

  /// The page and ayah-range tags for a downloaded item. Both come from the
  /// local quran data, so the list never waits on the network to describe
  /// what is already on disk.
  List<String> _tagsFor(Map<String, dynamic> item) {
    final tags = <String>[];

    if (item['isRange'] != true) {
      final pageNumber = item['pageNumber'] as int?;
      if (pageNumber == null) return tags;
      tags.add('صفحة $pageNumber');
      try {
        final segments = getPageData(pageNumber);
        for (final segment in segments) {
          final start = segment['start'] as int;
          final end = segment['end'] as int;
          final name = getSurahNameArabic(segment['surah'] as int);
          tags.add(
            segments.length > 1 ? '$name: آية $start-$end' : 'آية $start-$end',
          );
        }
      } catch (e) {
        debugPrint("Page tag error: $e");
      }
      return tags;
    }

    final surahNumber = _surahNumberOf(item);
    final start = item['startAyah'] as int? ?? 0;
    final end = item['endAyah'] as int? ?? 0;
    if (surahNumber == null || start < 1 || end < start) return tags;

    try {
      final firstPage = getPageNumber(surahNumber, start);
      final lastPage = getPageNumber(surahNumber, end);
      tags.add(
        firstPage == lastPage ? 'صفحة $firstPage' : 'صفحات $firstPage-$lastPage',
      );
      tags.add('آية $start-$end');
    } catch (e) {
      debugPrint("Range tag error: $e");
    }
    return tags;
  }

  /// The reciter a download was made with. Items saved before the picker
  /// existed can only be the default reciter, which was the only one then.
  String _reciterNameFor(Map<String, dynamic> item) {
    return reciterForFolder(item['reciterFolder'] as String?).arabicName;
  }

  /// Items saved before the surah number was stored keep it in their file id,
  /// as `range_<surah>_<start>_<end>`.
  int? _surahNumberOf(Map<String, dynamic> item) {
    final stored = item['surahNumber'];
    if (stored is int) return stored;
    final fileId = item['fileId'] as String? ?? '';
    if (fileId.startsWith('range_')) {
      final parts = fileId.split('_');
      if (parts.length >= 4) return int.tryParse(parts[1]);
    }
    return null;
  }

  void _updateStatus(String status, [double? progress]) {
    if (!mounted) return;
    setState(() {
      _statusText = status;
      if (progress != null) {
        _progress = progress;
      }
    });
  }

  Future<void> _startProcess() async {
    FocusScope.of(context).unfocus();
    
    // We don't need to request storage permissions because getApplicationDocumentsDirectory()
    // is an app-specific directory that doesn't require any permissions to read or write!

    if (_isPageMode) {
      final pageStr = _pageController.text.trim();
      final pageNum = int.tryParse(pageStr);
      
      if (pageNum == null || pageNum < 1 || pageNum > 604) {
        _showError("يرجى إدخال رقم صفحة صحيح (1-604).");
        return;
      }

      setState(() {
        _isDownloading = true;
        _progress = 0.0;
        _statusText = "Starting...";
      });

      try {
        await _processPage(pageNum);
      } catch (e) {
        _showError("An unexpected error occurred: $e");
      } finally {
        if (mounted) {
          setState(() {
            _isDownloading = false;
          });
        }
      }
    } else {
      if (_selectedSurahNumber == null) {
        _showError("يرجى اختيار السورة.");
        return;
      }
      final start = int.tryParse(_startAyahController.text.trim());
      final end = int.tryParse(_endAyahController.text.trim());
      
      if (start == null || end == null || start < 1 || end < start) {
        _showError("يرجى إدخال نطاق آيات صحيح.");
        return;
      }
      
      setState(() {
        _isDownloading = true;
        _progress = 0.0;
        _statusText = "Starting...";
      });

      try {
        await _processAyahRange(_selectedSurahNumber!, start, end);
      } catch (e) {
        _showError("An unexpected error occurred: $e");
      } finally {
        if (mounted) {
          setState(() {
            _isDownloading = false;
          });
        }
      }
    }
  }

  Future<void> _processPage(int pageNumber) async {
    _updateStatus("Reading page data...");
    final pageData = _getPageMapping(pageNumber);
    final ayahs = pageData['mapping'] as List<Map<String, int>>;
    final surahNumber = pageData['surahNumber'] as int;
    final surahName = pageData['surahName'] as String;
    final startAyah = pageData['startAyah'] as int;
    final endAyah = pageData['endAyah'] as int;

    if (ayahs.isEmpty) {
      _showError("No ayahs found for this page.");
      return;
    }

    int totalAyahs = ayahs.length;
    _updateStatus("Found $totalAyahs ayahs. Checking cache/downloading...", 0.1);

    Directory cacheDir = await getApplicationSupportDirectory();
    if (!mounted) return;
    final cacheDirPath = _cacheDirFor("${cacheDir.path}/ayah_cache");
    await Directory(cacheDirPath).create(recursive: true);

    final audioFiles = await _downloadAyahs(
      surahs: [for (final ayah in ayahs) ayah['surah']!],
      ayahs: [for (final ayah in ayahs) ayah['ayah']!],
      cacheDirPath: cacheDirPath,
    );
    if (audioFiles == null || !mounted) return;

    _updateStatus("Stitching files with FFmpeg...", 0.8);
    
    Directory downloadsDir = await _getDownloadsDirectory();
    if (!mounted) return;
    String outputFilename = "${downloadsDir.path}/page_$pageNumber.mp3";
    String jsonFilename = "${downloadsDir.path}/page_$pageNumber.json";
    
    bool success = await _stitchAudios(audioFiles, outputFilename, cacheDirPath);
    if (!mounted) return;

    if (success) {
      final metadata = {
        'isRange': false,
        'pageNumber': pageNumber,
        'surahNumber': surahNumber,
        'reciterFolder': _reciterFolder,
        'surahName': surahName,
        'startAyah': startAyah,
        'endAyah': endAyah,
        'fileId': 'page_$pageNumber',
      };
      await File(jsonFilename).writeAsString(json.encode(metadata));

      _updateStatus("Success! Saved to QuranDownloads.", 1.0);
      setState(() {
        _currentAudioPath = outputFilename;
        _currentAudioTitle = surahName;
        _currentAudioSubtitle = 'صفحة $pageNumber';
        _downloadedPages.removeWhere((p) => p['fileId'] == metadata['fileId']);
        _downloadedPages.add(metadata);
        _downloadedPages.sort((a, b) {
          bool aIsRange = a['isRange'] ?? false;
          bool bIsRange = b['isRange'] ?? false;
          if (aIsRange == bIsRange) {
            if (aIsRange) {
              return (a['fileId'] as String? ?? '').compareTo(b['fileId'] as String? ?? '');
            } else {
              return (a['pageNumber'] as int? ?? 0).compareTo(b['pageNumber'] as int? ?? 0);
            }
          }
          return aIsRange ? 1 : -1;
        });
      });
      _playAudio();
      _showSuccessDialog("Page $pageNumber successfully saved to:\n$outputFilename");
    } else {
      _showError("Failed during stitching process.");
    }
  }

  Future<void> _processAyahRange(int surahNumber, int startAyah, int endAyah) async {
    _updateStatus("Reading surah data...");
    final int totalAyahs = getVerseCount(surahNumber);
    final String surahName = getSurahNameArabic(surahNumber);

    if (startAyah < 1 || endAyah > totalAyahs || startAyah > endAyah) {
      _showError("Invalid ayah range. Surah has $totalAyahs ayahs.");
      return;
    }

    int rangeCount = endAyah - startAyah + 1;
    _updateStatus("Found $rangeCount ayahs. Checking cache/downloading...", 0.1);

    Directory cacheDir = await getApplicationSupportDirectory();
    if (!mounted) return;
    final cacheDirPath = _cacheDirFor("${cacheDir.path}/ayah_cache");
    await Directory(cacheDirPath).create(recursive: true);

    final audioFiles = await _downloadAyahs(
      surahs: List<int>.filled(rangeCount, surahNumber),
      ayahs: [for (var i = 0; i < rangeCount; i++) startAyah + i],
      cacheDirPath: cacheDirPath,
    );
    if (audioFiles == null || !mounted) return;

    _updateStatus("Stitching files with FFmpeg...", 0.8);
    
    Directory downloadsDir = await _getDownloadsDirectory();
    if (!mounted) return;
    String outputFilename = "${downloadsDir.path}/range_${surahNumber}_${startAyah}_${endAyah}.mp3";
    String jsonFilename = "${downloadsDir.path}/range_${surahNumber}_${startAyah}_${endAyah}.json";
    
    bool success = await _stitchAudios(audioFiles, outputFilename, cacheDirPath);
    if (!mounted) return;

    if (success) {
      final metadata = {
        'isRange': true,
        'pageNumber': null,
        'surahNumber': surahNumber,
        'reciterFolder': _reciterFolder,
        'surahName': surahName,
        'startAyah': startAyah,
        'endAyah': endAyah,
        'fileId': 'range_${surahNumber}_${startAyah}_${endAyah}',
      };
      await File(jsonFilename).writeAsString(json.encode(metadata));

      _updateStatus("Success! Saved to QuranDownloads.", 1.0);
      setState(() {
        _currentAudioPath = outputFilename;
        _currentAudioTitle = surahName;
        _currentAudioSubtitle = 'آية $startAyah-$endAyah';
        _downloadedPages.removeWhere((p) => p['fileId'] == metadata['fileId']);
        _downloadedPages.add(metadata);
        _downloadedPages.sort((a, b) {
          bool aIsRange = a['isRange'] ?? false;
          bool bIsRange = b['isRange'] ?? false;
          if (aIsRange == bIsRange) {
            if (aIsRange) {
              return (a['fileId'] as String? ?? '').compareTo(b['fileId'] as String? ?? '');
            } else {
              return (a['pageNumber'] as int? ?? 0).compareTo(b['pageNumber'] as int? ?? 0);
            }
          }
          return aIsRange ? 1 : -1;
        });
      });
      _playAudio();
      _showSuccessDialog("Ayah range successfully saved to:\n$outputFilename");
    } else {
      _showError("Failed during stitching process.");
    }
  }

  /// Page to ayah mapping taken from the bundled `quran` package, so the
  /// metadata no longer needs a network round trip before the audio downloads.
  Map<String, dynamic> _getPageMapping(int pageNumber) {
    final pageData = getPageData(pageNumber);
    final mapping = <Map<String, int>>[];
    for (final entry in pageData) {
      final surah = entry['surah'] as int;
      final start = entry['start'] as int;
      final end = entry['end'] as int;
      for (int ayah = start; ayah <= end; ayah++) {
        mapping.add({'surah': surah, 'ayah': ayah});
      }
    }
    final first = pageData.first;
    final last = pageData.last;
    return {
      'mapping': mapping,
      'surahNumber': first['surah'] as int,
      'surahName': getSurahNameArabic(first['surah'] as int),
      'startAyah': first['start'] as int,
      'endAyah': last['end'] as int,
    };
  }

  /// Runs the batch in a background isolate so navigation, scrolling and
  /// playback stay smooth, and reports progress at most every 200ms.
  ///
  /// Returns the files to stitch in order, or null when the batch was
  /// cancelled or nothing could be downloaded.
  Future<List<String>?> _downloadAyahs({
    required List<int> surahs,
    required List<int> ayahs,
    required String cacheDirPath,
  }) async {
    final worker = AyahDownloadWorker(
      baseUrl: 'https://everyayah.com/data/$_reciterFolder/',
      cacheDirPath: cacheDirPath,
      surahs: surahs,
      ayahs: ayahs,
    );
    _downloadWorker = worker;
    _isPaused = false;

    AyahDownloadResult result;
    try {
      result = await worker.start(
        onProgress: (progress) {
          if (!mounted) return;
          setState(() {
            _progress = 0.1 + (0.7 * progress.fraction);
            _statusText =
                'تحميل ${progress.done} من ${progress.total}'
                ' (جديد ${progress.downloaded}، محفوظ ${progress.skipped}'
                '${progress.failed > 0 ? '، فشل ${progress.failed}' : ''})';
          });
        },
      );
    } catch (e) {
      _downloadWorker = null;
      _showError('تعذر بدء التحميل: $e');
      return null;
    }
    _downloadWorker = null;
    _isPaused = false;

    if (result.cancelled) {
      if (mounted) {
        setState(() {
          _progress = 0;
          _statusText = 'تم إلغاء التحميل، والملفات المكتملة محفوظة.';
        });
      }
      return null;
    }

    if (result.available == 0) {
      _showError(
        'فشل تحميل كل الآيات.'
        '${result.firstError != null ? ' (${result.firstError})' : ''}',
      );
      return null;
    }

    if (result.failed > 0) {
      _showError(
        'تعذر تحميل ${result.failed} من ${result.total} آية، وسيتم دمج الباقي.'
        '${result.firstError != null ? ' (${result.firstError})' : ''}',
      );
    }

    final files = <String>[];
    for (var i = 0; i < surahs.length; i++) {
      final name =
          '${surahs[i].toString().padLeft(3, '0')}'
          '${ayahs[i].toString().padLeft(3, '0')}.mp3';
      final path = '$cacheDirPath/$name';
      if (await File(path).exists()) {
        files.add(path);
      }
    }
    return files;
  }

  Future<bool> _stitchAudios(List<String> audioFiles, String outputFilename, String cacheDirPath) async {
    String listFilePath = "$cacheDirPath/inputs.txt";
    File listFile = File(listFilePath);
    
    StringBuffer sb = StringBuffer();
    for (String file in audioFiles) {
      // FFmpeg requires quotes around paths if they have spaces, and forward slashes.
      String safePath = file.replaceAll('\\', '/');
      sb.writeln("file '$safePath'");
    }
    await listFile.writeAsString(sb.toString());
    
    String command = "-f concat -safe 0 -i '$listFilePath' -c copy -y '$outputFilename'";
    
    final session = await FFmpegKit.execute(command);
    final returnCode = await session.getReturnCode();
    
    if (ReturnCode.isSuccess(returnCode)) {
      return true;
    } else {
      final logs = await session.getAllLogsAsString();
      debugPrint("FFmpeg Error: $logs");
      return false;
    }
  }

  Future<Directory> _getDownloadsDirectory() async {
    Directory docsDir = await getApplicationDocumentsDirectory();
    Directory quranDir = Directory("${docsDir.path}/QuranDownloads");
    if (!await quranDir.exists()) {
      await quranDir.create(recursive: true);
    }
    return quranDir;
  }

  Future<void> _loadDownloadedPages() async {
    try {
      Directory quranDir = await _getDownloadsDirectory();
      List<Map<String, dynamic>> pages = [];
      if (await quranDir.exists()) {
        await for (var entity in quranDir.list()) {
          if (entity is File && entity.path.endsWith('.mp3')) {
            String filename = entity.uri.pathSegments.last;
            if (filename.startsWith('page_') || filename.startsWith('range_')) {
              String baseName = filename.substring(0, filename.length - 4);
              File jsonFile = File("${quranDir.path}/$baseName.json");
              if (await jsonFile.exists()) {
                final jsonContent = await jsonFile.readAsString();
                pages.add(json.decode(jsonContent));
              } else {
                if (baseName.startsWith('page_')) {
                  int? pageNum = int.tryParse(baseName.substring(5));
                  if (pageNum != null) {
                    pages.add({
                      'isRange': false,
                      'pageNumber': pageNum,
                      'surahName': 'غير معروف',
                      'startAyah': 0,
                      'endAyah': 0,
                      'fileId': baseName,
                    });
                  }
                }
              }
            }
          }
        }
      }
      pages.sort((a, b) {
        bool aIsRange = a['isRange'] ?? false;
        bool bIsRange = b['isRange'] ?? false;
        if (aIsRange == bIsRange) {
          if (aIsRange) {
            return (a['fileId'] as String? ?? '').compareTo(b['fileId'] as String? ?? '');
          } else {
            return (a['pageNumber'] as int? ?? 0).compareTo(b['pageNumber'] as int? ?? 0);
          }
        }
        return aIsRange ? 1 : -1;
      });
      if (mounted) {
        setState(() {
          _downloadedPages = pages;
        });
      }
    } catch (e) {
      debugPrint("Error loading downloaded pages: $e");
    }
  }

  Future<void> _playAudio() async {
    final path = _currentAudioPath;
    if (path == null) return;

    if (!await File(path).exists()) {
      _showError("الملف الصوتي غير موجود، يرجى تحميله مرة أخرى.");
      return;
    }

    try {
      final source = AudioSource.uri(
        Uri.file(path),
        tag: MediaItem(
          id: path,
          album: "القرآن الكريم",
          // The notification and the lock screen show these, so they carry the
          // surah and the reciter rather than a generic title.
          title: _currentAudioTitle,
          artist: _currentAudioSubtitle.isEmpty
              ? reciterForFolder(_reciterFolder).arabicName
              : '${reciterForFolder(_reciterFolder).arabicName} · $_currentAudioSubtitle',
        ),
      );
      await _audioPlayer.setAudioSource(source);
      await _audioPlayer.play();
    } catch (e) {
      debugPrint("Playback error: $e");
      _showError("تعذر تشغيل الملف الصوتي.");
    }
  }

  Future<void> _togglePlayPause() async {
    if (_isPlaying) {
      await _audioPlayer.pause();
    } else {
      await _audioPlayer.play();
    }
  }

  Future<void> _toggleRepeat() async {
    setState(() {
      _isRepeat = !_isRepeat;
    });
    await _audioPlayer.setLoopMode(_isRepeat ? LoopMode.one : LoopMode.off);
  }

  String _formatDuration(Duration d) {
    String twoDigits(int n) => n.toString().padLeft(2, "0");
    String twoDigitMinutes = twoDigits(d.inMinutes.remainder(60));
    String twoDigitSeconds = twoDigits(d.inSeconds.remainder(60));
    if (d.inHours > 0) {
      return "${twoDigits(d.inHours)}:$twoDigitMinutes:$twoDigitSeconds";
    }
    return "$twoDigitMinutes:$twoDigitSeconds";
  }

  void _showError(String message) {
    if (!mounted) return;
    _updateStatus("خطأ", 0.0);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message, textDirection: TextDirection.rtl), backgroundColor: Colors.red),
    );
  }

  void _showSuccessDialog(String message) {
    if (!mounted) return;
    showDialog(
      context: context,
      builder: (context) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: const Text("تم بنجاح 🎉"),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("حسناً"),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Icon(Icons.menu_book, size: 80, color: colorScheme.primary),
              const SizedBox(height: 32),

              GlassCard(
                padding: const EdgeInsets.all(16),
                child: DropdownMenu<String>(
                  key: ValueKey('reciter_$_reciterFolder'),
                  expandedInsets: EdgeInsets.zero,
                  menuHeight: 320,
                  enableFilter: true,
                  requestFocusOnTap: true,
                  label: const Text('القارئ'),
                  leadingIcon: const Icon(Icons.record_voice_over_outlined),
                  initialSelection: _reciterFolder,
                  onSelected: (folder) {
                    if (folder != null) _setReciter(folder);
                  },
                  dropdownMenuEntries: [
                    for (final reciter in kReciters)
                      DropdownMenuEntry<String>(
                        value: reciter.folder,
                        label: reciter.arabicName,
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              GlassCard(
                padding: const EdgeInsets.all(4),
                child: Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => _isPageMode = true),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                            color: _isPageMode ? colorScheme.primaryContainer : Colors.transparent,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            "صفحة كاملة",
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: _isPageMode ? colorScheme.onPrimaryContainer : colorScheme.onSurface,
                            ),
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => _isPageMode = false),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                            color: !_isPageMode ? colorScheme.primaryContainer : Colors.transparent,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            "نطاق آيات",
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: !_isPageMode ? colorScheme.onPrimaryContainer : colorScheme.onSurface,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              
              GlassCard(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    if (_isPageMode) ...[
                      DropdownMenu<int>(
                        expandedInsets: EdgeInsets.zero,
                        menuHeight: 300,
                        enableFilter: true,
                        requestFocusOnTap: true,
                        label: const Text('اختر السورة'),
                        leadingIcon: const Icon(Icons.search),
                        onSelected: (int? surah) {
                          setState(() {
                            _pageModeSurah = surah;
                            _pageInSurah = null;
                          });
                        },
                        dropdownMenuEntries: List.generate(
                          surahNames.length,
                          (index) => DropdownMenuEntry<int>(
                            value: index + 1,
                            label: "${index + 1}. ${surahNames[index]}",
                          ),
                        ),
                      ),
                      if (_pageModeSurah != null) ...[
                        const SizedBox(height: 16),
                        DropdownMenu<int>(
                          key: ValueKey('pages_of_$_pageModeSurah'),
                          expandedInsets: EdgeInsets.zero,
                          menuHeight: 300,
                          label: Text(
                            'صفحة من ${surahNames[_pageModeSurah! - 1]}',
                          ),
                          onSelected: (int? page) {
                            if (page == null) return;
                            setState(() {
                              _pageInSurah = page;
                              _pageController.text = '$page';
                            });
                          },
                          dropdownMenuEntries: _pagesOfSelectedSurah(),
                        ),
                      ],
                      const SizedBox(height: 16),
                      TextField(
                        controller: _pageController,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: "رقم الصفحة (1-604)",
                          helperText: _pageInSurah == null
                              ? "اختر السورة والصفحة، أو اكتب رقم الصفحة مباشرة"
                              : null,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          prefixIcon: const Icon(Icons.numbers),
                        ),
                        enabled: !_isDownloading,
                      ),
                    ] else ...[
                      DropdownMenu<int>(
                        expandedInsets: EdgeInsets.zero,
                        menuHeight: 300,
                        enableFilter: true,
                        requestFocusOnTap: true,
                        label: const Text('اختر السورة'),
                        leadingIcon: const Icon(Icons.search),
                        onSelected: (int? surah) {
                          setState(() {
                            _selectedSurahNumber = surah;
                          });
                        },
                        dropdownMenuEntries: List.generate(
                          surahNames.length,
                          (index) => DropdownMenuEntry<int>(
                            value: index + 1,
                            label: "${index + 1}. ${surahNames[index]}",
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _startAyahController,
                              keyboardType: TextInputType.number,
                              decoration: InputDecoration(
                                labelText: "من آية",
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              enabled: !_isDownloading,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: TextField(
                              controller: _endAyahController,
                              keyboardType: TextInputType.number,
                              decoration: InputDecoration(
                                labelText: "إلى آية",
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              enabled: !_isDownloading,
                            ),
                          ),
                        ],
                      ),
                    ],
                    const SizedBox(height: 16),
                    if (_isDownloading) ...[
                      LinearProgressIndicator(value: _progress),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          TextButton.icon(
                            onPressed: () {
                              final worker = _downloadWorker;
                              if (worker == null) return;
                              if (_isPaused) {
                                worker.resume();
                              } else {
                                worker.pause();
                              }
                              setState(() {
                                _isPaused = !_isPaused;
                                _statusText = _isPaused
                                    ? 'التحميل متوقف مؤقتًا، والملفات المكتملة محفوظة.'
                                    : 'استئناف التحميل...';
                              });
                            },
                            icon: Icon(
                              _isPaused ? Icons.play_arrow : Icons.pause,
                              size: 18,
                            ),
                            label: Text(_isPaused ? 'استئناف' : 'إيقاف مؤقت'),
                          ),
                          const SizedBox(width: 8),
                          TextButton.icon(
                            onPressed: () => _downloadWorker?.cancel(),
                            icon: const Icon(Icons.close, size: 18),
                            label: const Text('إلغاء'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                    ],
                    Text(
                      _statusText,
                      textAlign: TextAlign.center,
                      style: textTheme.bodyMedium?.copyWith(color: colorScheme.onSurfaceVariant),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: _isDownloading ? null : _startProcess,
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size(double.infinity, 50),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      child: const Text("تحميل"),
                    ),
                  ],
                ),
              ),

              if (_currentAudioPath != null) ...[
                const SizedBox(height: 32),
                Text(
                  "المشغل الصوتي",
                  style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                GlassCard(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(_formatDuration(_position), style: textTheme.labelLarge),
                          Expanded(
                            child: SliderTheme(
                              data: SliderThemeData(
                                activeTrackColor: colorScheme.primaryContainer,
                                inactiveTrackColor: colorScheme.surfaceContainerHighest,
                                thumbColor: colorScheme.primaryContainer,
                              ),
                              child: Slider(
                                value: _position.inSeconds.toDouble(),
                                max: _duration.inSeconds.toDouble() > 0 ? _duration.inSeconds.toDouble() : 1.0,
                                onChanged: (value) async {
                                  final position = Duration(seconds: value.toInt());
                                  await _audioPlayer.seek(position);
                                },
                              ),
                            ),
                          ),
                          Text(_formatDuration(_duration), style: textTheme.labelLarge),
                        ],
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.repeat, size: 26),
                            tooltip: _isRepeat
                                ? 'إيقاف التكرار'
                                : 'تكرار المقطع',
                            color: _isRepeat
                                ? colorScheme.onSecondaryContainer
                                : colorScheme.onSurfaceVariant,
                            style: IconButton.styleFrom(
                              backgroundColor: _isRepeat
                                  ? colorScheme.secondaryContainer
                                  : colorScheme.surfaceContainerHighest,
                              minimumSize: const Size(48, 48),
                            ),
                            onPressed: _toggleRepeat,
                          ),
                          const SizedBox(width: 16),
                          IconButton.filled(
                            iconSize: 48,
                            icon: Icon(_isPlaying ? Icons.pause : Icons.play_arrow),
                            onPressed: _togglePlayPause,
                          ),
                          const SizedBox(width: 48), // Balance the row
                        ],
                      ),
                    ],
                  ),
                ),
              ],
              
              if (_downloadedPages.isNotEmpty) ...[
                const SizedBox(height: 32),
                Text(
                  "الصفحات المحملة",
                  style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _downloadedPages.length,
                  itemBuilder: (context, index) {
                    final item = _downloadedPages[index];
                    final surahName =
                        item['surahName'] as String? ?? 'غير معروف';
                    final fileId = item['fileId'];

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12.0),
                      child: GlassCard(
                        padding: const EdgeInsets.all(12),
                        child: ListTile(
                          title: Text(
                            surahName,
                            style: textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          subtitle: Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: [
                                _TagChip(label: _reciterNameFor(item)),
                                for (final tag in _tagsFor(item))
                                  _TagChip(label: tag),
                              ],
                            ),
                          ),
                          trailing: Icon(
                            Icons.play_circle_fill,
                            color: colorScheme.primary,
                            size: 32,
                          ),
                          onTap: () async {
                            Directory dir = await _getDownloadsDirectory();
                            String path = "${dir.path}/$fileId.mp3";
                            setState(() {
                              _currentAudioPath = path;
                              _currentAudioTitle = surahName;
                              final tags = _tagsFor(item);
                              _currentAudioSubtitle =
                                  tags.length > 1 ? tags[1] : '';
                              _statusText = "جاهز لتشغيل $surahName";
                            });
                            _playAudio();
                          },
                        ),
                      ),
                    );
                  },
                ),
              ],
              const SizedBox(height: 80),
            ],
          ),
        ),
      ),
    );
  }
}


/// A small pill showing which page and ayah range a download covers.
class _TagChip extends StatelessWidget {
  final String label;

  const _TagChip({required this.label});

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
