// Temporary verification of the download worker. Not part of the app.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:curasat_eljana/services/ayah_download_worker.dart';

Future<HttpServer> serve({Set<String> fail = const {}}) async {
  final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
  server.listen((request) async {
    final name = request.uri.pathSegments.last;
    await Future<void>.delayed(const Duration(milliseconds: 40));
    if (fail.contains(name)) {
      request.response.statusCode = 500;
      await request.response.close();
      return;
    }
    request.response.add(List<int>.filled(4096, 7));
    await request.response.close();
  });
  return server;
}

void main() {
  test('downloads, skips existing files, pauses and resumes', () async {
    final server = await serve();
    final dir = await Directory.systemTemp.createTemp('ayah_test');
    final base = 'http://127.0.0.1:${server.port}/';

    final worker = AyahDownloadWorker(
      baseUrl: base,
      cacheDirPath: dir.path,
      surahs: List<int>.filled(5, 1),
      ayahs: [1, 2, 3, 4, 5],
    );

    var paused = false;
    var pausedAt = -1;
    final progressSeen = <int>[];
    final done = worker.start(
      onProgress: (p) {
        progressSeen.add(p.done);
        if (!paused && p.done >= 1) {
          paused = true;
          pausedAt = p.done;
          worker.pause();
          Future<void>.delayed(const Duration(milliseconds: 500), () {
            expect(
              progressSeen.last,
              pausedAt,
              reason: 'pausing must stop fetching new items',
            );
            worker.resume();
          });
        }
      },
    );
    final result = await done;
    expect(result.cancelled, isFalse);
    expect(result.downloaded, 5);
    expect(result.failed, 0);
    expect(progressSeen.length, lessThan(6));
    for (var i = 1; i <= 5; i++) {
      expect(
        await File('${dir.path}/00100$i.mp3').exists(),
        isTrue,
        reason: 'ayah $i should be on disk',
      );
    }

    // Second pass: nothing should be fetched again.
    final again = AyahDownloadWorker(
      baseUrl: base,
      cacheDirPath: dir.path,
      surahs: List<int>.filled(5, 1),
      ayahs: [1, 2, 3, 4, 5],
    );
    final second = await again.start(onProgress: (_) {});
    expect(second.downloaded, 0);
    expect(second.skipped, 5);

    await server.close(force: true);
    await dir.delete(recursive: true);
  });

  test('a failing ayah does not abort the batch', () async {
    final server = await serve(fail: {'001003.mp3'});
    final dir = await Directory.systemTemp.createTemp('ayah_fail');
    final worker = AyahDownloadWorker(
      baseUrl: 'http://127.0.0.1:${server.port}/',
      cacheDirPath: dir.path,
      surahs: List<int>.filled(4, 1),
      ayahs: [1, 2, 3, 4],
    );
    final result = await worker.start(onProgress: (_) {});
    expect(result.downloaded, 3);
    expect(result.failed, 1);
    expect(result.firstError, contains('001003.mp3'));
    expect(result.available, 3);
    expect(await File('${dir.path}/001003.mp3').exists(), isFalse);
    await server.close(force: true);
    await dir.delete(recursive: true);
  });

  test('cancel stops the batch and keeps finished files', () async {
    final server = await serve();
    final dir = await Directory.systemTemp.createTemp('ayah_cancel');
    final worker = AyahDownloadWorker(
      baseUrl: 'http://127.0.0.1:${server.port}/',
      cacheDirPath: dir.path,
      surahs: List<int>.filled(8, 1),
      ayahs: [1, 2, 3, 4, 5, 6, 7, 8],
    );
    var cancelled = false;
    final result = await worker.start(
      onProgress: (p) {
        if (!cancelled && p.done >= 2) {
          cancelled = true;
          worker.cancel();
        }
      },
    );
    expect(result.cancelled, isTrue);
    expect(result.done, lessThan(8));
    final files = dir.listSync().whereType<File>().toList();
    expect(files, isNotEmpty);
    expect(
      files.where((f) => f.path.endsWith('.part')),
      isEmpty,
      reason: 'no half written file should be left behind',
    );
    await server.close(force: true);
    await dir.delete(recursive: true);
  });
}
