import 'dart:async';
import 'dart:io';
import 'dart:isolate';

import 'package:http/http.dart' as http;

/// Downloads a batch of ayah files in a background isolate, with real pause and
/// cancel.
///
/// The isolate never touches the UI isolate: progress and control travel over
/// ports. Files are written to `<cacheDir>/<surah><ayah>.mp3`, the layout the
/// app has always used, so nothing on disk is orphaned and an existing file is
/// never downloaded again.
class AyahDownloadWorker {
  final String baseUrl;
  final String cacheDirPath;
  final List<int> surahs;
  final List<int> ayahs;

  Isolate? _isolate;
  ReceivePort? _events;
  SendPort? _control;
  Completer<AyahDownloadResult>? _completer;

  AyahDownloadWorker({
    required this.baseUrl,
    required this.cacheDirPath,
    required this.surahs,
    required this.ayahs,
  });

  int get total => surahs.length;

  /// Starts the download. [onProgress] is called at most every 200ms and on the
  /// last item, so the screen can update without rebuilding on every ayah.
  Future<AyahDownloadResult> start({
    required void Function(AyahDownloadProgress progress) onProgress,
  }) async {
    if (_completer != null) {
      throw StateError('already started');
    }
    final completer = Completer<AyahDownloadResult>();
    _completer = completer;
    _events = ReceivePort();

    _isolate = await Isolate.spawn(
      _workerMain,
      [_events!.sendPort, _config()],
      onError: _events!.sendPort,
      onExit: _events!.sendPort,
      errorsAreFatal: false,
    );

    var lastReport = DateTime.fromMillisecondsSinceEpoch(0);
    _events!.listen((message) {
      if (message is SendPort) {
        _control = message;
        return;
      }
      if (message is! Map) return;
      final type = message['type'] as String?;
      if (type == 'progress') {
        final progress = AyahDownloadProgress.fromMap(message);
        final now = DateTime.now();
        final isLast = progress.done >= progress.total;
        if (isLast || now.difference(lastReport).inMilliseconds >= 200) {
          lastReport = now;
          onProgress(progress);
        }
        return;
      }
      if (type == 'done' || type == 'cancelled') {
        if (!completer.isCompleted) {
          completer.complete(
            AyahDownloadResult.fromMap(message, cancelled: type == 'cancelled'),
          );
        }
        _close();
        return;
      }
      if (type == 'fatal') {
        if (!completer.isCompleted) {
          completer.completeError(
            StateError(message['error']?.toString() ?? 'download failed'),
          );
        }
        _close();
      }
    });

    return completer.future;
  }

  /// Stops fetching new items. Files already written stay on disk and are
  /// usable, and [resume] continues from the same point.
  void pause() => _control?.send('pause');

  void resume() => _control?.send('resume');

  /// Stops the batch for good. Completed files stay; a partial file is removed.
  void cancel() {
    if (_control != null) {
      _control!.send('cancel');
    } else {
      _isolate?.kill(priority: Isolate.immediate);
      _close();
      if (_completer != null && !_completer!.isCompleted) {
        _completer!.complete(
          const AyahDownloadResult(
            done: 0,
            total: 0,
            downloaded: 0,
            skipped: 0,
            failed: 0,
            cancelled: true,
          ),
        );
      }
    }
  }

  void _close() {
    _events?.close();
    _events = null;
    _isolate = null;
    _control = null;
  }

  Map<String, dynamic> _config() => {
    'baseUrl': baseUrl,
    'dir': cacheDirPath,
    'surahs': surahs,
    'ayahs': ayahs,
  };
}

/// One progress tick from the worker.
class AyahDownloadProgress {
  final int done;
  final int total;
  final int downloaded;
  final int skipped;
  final int failed;

  const AyahDownloadProgress({
    required this.done,
    required this.total,
    required this.downloaded,
    required this.skipped,
    required this.failed,
  });

  double get fraction => total == 0 ? 0 : done / total;

  factory AyahDownloadProgress.fromMap(Map<dynamic, dynamic> map) =>
      AyahDownloadProgress(
        done: map['done'] as int? ?? 0,
        total: map['total'] as int? ?? 0,
        downloaded: map['downloaded'] as int? ?? 0,
        skipped: map['skipped'] as int? ?? 0,
        failed: map['failed'] as int? ?? 0,
      );
}

/// What a finished batch reports. [failed] items are listed in [firstError].
class AyahDownloadResult {
  final int done;
  final int total;
  final int downloaded;
  final int skipped;
  final int failed;
  final bool cancelled;
  final String? firstError;

  const AyahDownloadResult({
    required this.done,
    required this.total,
    required this.downloaded,
    required this.skipped,
    required this.failed,
    this.cancelled = false,
    this.firstError,
  });

  int get available => downloaded + skipped;

  factory AyahDownloadResult.fromMap(
    Map<dynamic, dynamic> map, {
    required bool cancelled,
  }) => AyahDownloadResult(
    done: map['done'] as int? ?? 0,
    total: map['total'] as int? ?? 0,
    downloaded: map['downloaded'] as int? ?? 0,
    skipped: map['skipped'] as int? ?? 0,
    failed: map['failed'] as int? ?? 0,
    cancelled: cancelled,
    firstError: map['firstError'] as String?,
  );
}

// ===================== isolate side =====================

Future<void> _workerMain(List<dynamic> args) async {
  final SendPort events = args[0] as SendPort;
  final Map<String, dynamic> config = args[1] as Map<String, dynamic>;

  final control = ReceivePort();
  events.send(control.sendPort);

  var paused = false;
  var cancelled = false;
  control.listen((message) {
    switch (message) {
      case 'pause':
        paused = true;
      case 'resume':
        paused = false;
      case 'cancel':
        cancelled = true;
    }
  });

  final baseUrl = config['baseUrl'] as String;
  final dirPath = config['dir'] as String;
  final surahs = (config['surahs'] as List).cast<int>();
  final ayahs = (config['ayahs'] as List).cast<int>();
  final total = surahs.length;

  var done = 0;
  var downloaded = 0;
  var skipped = 0;
  var failed = 0;
  String? firstError;
  final client = http.Client();

  void report(String type) {
    events.send({
      'type': type,
      'done': done,
      'total': total,
      'downloaded': downloaded,
      'skipped': skipped,
      'failed': failed,
      if (firstError != null) 'firstError': firstError,
    });
  }

  try {
    await Directory(dirPath).create(recursive: true);

    for (var i = 0; i < total; i++) {
      while (paused && !cancelled) {
        await Future<void>.delayed(const Duration(milliseconds: 120));
      }
      if (cancelled) {
        report('cancelled');
        return;
      }

      final name =
          '${surahs[i].toString().padLeft(3, '0')}'
          '${ayahs[i].toString().padLeft(3, '0')}.mp3';
      final file = File('$dirPath/$name');
      final partial = File('$dirPath/$name.part');

      try {
        if (await file.exists() && await file.length() > 1024) {
          skipped++;
        } else {
          final response = await client.get(Uri.parse('$baseUrl$name'));
          if (response.statusCode != 200) {
            throw 'HTTP ${response.statusCode}';
          }
          await partial.writeAsBytes(response.bodyBytes, flush: true);
          await partial.rename(file.path);
          downloaded++;
        }
      } catch (e) {
        failed++;
        firstError ??= '$name: $e';
        if (await partial.exists()) {
          await partial.delete();
        }
      }

      done++;
      report('progress');
    }

    report('done');
  } catch (e) {
    events.send({'type': 'fatal', 'error': e.toString()});
  } finally {
    client.close();
    control.close();
  }
}
