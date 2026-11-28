import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

class GgufFile {
  const GgufFile(this.file, this.bytes);
  final File file;
  final int bytes;
  String get name => file.uri.pathSegments.last;
}

class ModelTransferCancelled implements Exception {
  const ModelTransferCancelled();
  @override
  String toString() => 'Transfer cancelled. Downloaded data is kept for retry.';
}

/// File management only. Loading and inference belong to the native provider,
/// not this service or a second chat lifecycle. No requests occur on startup.
class GgufModelLibrary extends ChangeNotifier {
  GgufModelLibrary({
    required this.directory,
    HttpClient Function()? clientFactory,
  }) : _createClient = clientFactory ?? (() => HttpClient());

  final HttpClient Function() _createClient;

  static const maximumBytes = 16 * 1024 * 1024 * 1024;
  final Directory directory;
  HttpClient? _client;
  bool _cancelled = false;
  bool _disposed = false;
  bool busy = false;
  int receivedBytes = 0;
  int? totalBytes;
  double bytesPerSecond = 0;
  String? currentName;
  final Stopwatch _clock = Stopwatch();
  int _initialBytes = 0;
  int _lastNotification = 0;

  static Future<GgufModelLibrary> open() async {
    final root = await getApplicationSupportDirectory();
    // Deliberately outside directories targeted by the retired-engine cleanup.
    return GgufModelLibrary(
      directory: Directory('${root.path}/kinetix/models'),
    );
  }

  static String fileNameFor(Uri uri) {
    if (uri.scheme != 'https' ||
        uri.host.toLowerCase() != 'huggingface.co' ||
        uri.userInfo.isNotEmpty ||
        (uri.hasPort && uri.port != 443) ||
        uri.fragment.isNotEmpty ||
        uri.queryParameters.keys.any((key) => key != 'download')) {
      throw const FormatException(
        'Use a public HTTPS huggingface.co GGUF file URL.',
      );
    }
    final segments = uri.pathSegments;
    if (!segments.contains('resolve') || segments.isEmpty) {
      throw const FormatException(
        'Use the file download URL containing /resolve/, not /blob/.',
      );
    }
    final name = segments.last;
    if (!RegExp(
      r'^[a-zA-Z0-9][a-zA-Z0-9._-]{0,180}\.gguf$',
      caseSensitive: false,
    ).hasMatch(name)) {
      throw const FormatException('The URL must end in a safe .gguf filename.');
    }
    return name;
  }

  static bool validHeader(List<int> bytes) {
    if (bytes.length < 8 ||
        bytes[0] != 0x47 ||
        bytes[1] != 0x47 ||
        bytes[2] != 0x55 ||
        bytes[3] != 0x46)
      return false;
    final version = ByteData.sublistView(
      Uint8List.fromList(bytes.take(8).toList()),
    ).getUint32(4, Endian.little);
    return version == 2 || version == 3;
  }

  Future<void> _verify(File file) async {
    final handle = await file.open();
    try {
      if (await handle.length() < 24 || !validHeader(await handle.read(8))) {
        throw const FormatException(
          'The file is not a supported GGUF v2/v3 model.',
        );
      }
    } finally {
      await handle.close();
    }
  }

  Future<List<GgufFile>> installed() async {
    await directory.create(recursive: true);
    final files = <GgufFile>[];
    await for (final entity in directory.list(followLinks: false)) {
      if (entity is File && entity.path.toLowerCase().endsWith('.gguf')) {
        files.add(GgufFile(entity, await entity.length()));
      }
    }
    return files..sort((a, b) => a.name.compareTo(b.name));
  }

  void _begin(String name) {
    if (_disposed) throw StateError('The model library is closed.');
    if (busy)
      throw StateError('Wait for the current model transfer to finish.');
    busy = true;
    _cancelled = false;
    receivedBytes = 0;
    totalBytes = null;
    bytesPerSecond = 0;
    currentName = name;
    _initialBytes = 0;
    _lastNotification = 0;
    _clock
      ..reset()
      ..start();
    _emit();
  }

  void _emit() {
    if (!_disposed) notifyListeners();
  }

  void _progress(int bytes) {
    receivedBytes += bytes;
    final elapsed = _clock.elapsedMilliseconds;
    if (elapsed > 0)
      bytesPerSecond = (receivedBytes - _initialBytes) * 1000 / elapsed;
    if (elapsed - _lastNotification >= 100) {
      _lastNotification = elapsed;
      _emit();
    }
  }

  void _checkCancelled() {
    if (_cancelled) throw const ModelTransferCancelled();
  }

  void cancel() {
    if (!busy) return;
    _cancelled = true;
    _client?.close(force: true);
  }

  Future<void> _ensureAbsent(File file) async {
    if (await FileSystemEntity.type(file.path, followLinks: false) !=
        FileSystemEntityType.notFound) {
      throw StateError(
        'A file named ${file.uri.pathSegments.last} already exists. Delete it before replacing it.',
      );
    }
  }

  Future<void> importFile(File source) async {
    final name = source.uri.pathSegments.last;
    if (!RegExp(
      r'^[a-zA-Z0-9][a-zA-Z0-9._-]{0,180}\.gguf$',
      caseSensitive: false,
    ).hasMatch(name)) {
      throw const FormatException(
        'Choose a .gguf file with a simple filename.',
      );
    }
    _begin(name);
    final temporary = File('${directory.path}/$name.import');
    try {
      await directory.create(recursive: true);
      final target = File('${directory.path}/$name');
      await _ensureAbsent(target);
      await _verify(source);
      totalBytes = await source.length();
      if (totalBytes! > maximumBytes)
        throw StateError('Models larger than 16 GiB are not supported.');
      final handle = await temporary.open(mode: FileMode.write);
      try {
        await for (final chunk in source.openRead()) {
          _checkCancelled();
          await handle.writeFrom(chunk);
          _progress(chunk.length);
        }
        await handle.flush();
      } finally {
        await handle.close();
      }
      _checkCancelled();
      if (await temporary.length() != totalBytes)
        throw const FileSystemException(
          'The source changed while being imported.',
        );
      await _verify(temporary);
      await temporary.rename(target.path);
    } finally {
      try {
        if (await temporary.exists()) await temporary.delete();
      } finally {
        _finish();
      }
    }
  }

  Future<int> clearIncompleteDownloads() async {
    if (busy) throw StateError('Wait for the current transfer to finish.');
    await directory.create(recursive: true);
    var removed = 0;
    await for (final entity in directory.list(followLinks: false)) {
      if (entity is File &&
          RegExp(
            r'\.gguf\.(part|download\.json|import)$',
            caseSensitive: false,
          ).hasMatch(entity.path)) {
        await entity.delete();
        removed++;
      }
    }
    return removed;
  }

  Future<void> download(Uri uri) async {
    final name = fileNameFor(uri);
    _begin(name);
    final partial = File('${directory.path}/$name.part');
    final metadata = File('${directory.path}/$name.download.json');
    try {
      await directory.create(recursive: true);
      final target = File('${directory.path}/$name');
      await _ensureAbsent(target);
      Map<String, dynamic> saved = {};
      if (await metadata.exists()) {
        try {
          saved =
              jsonDecode(await metadata.readAsString()) as Map<String, dynamic>;
        } catch (_) {
          saved = {};
        }
      }
      final validator = saved['etag'];
      // Never concatenate data from different revisions or unvalidated servers.
      var offset =
          await partial.exists() &&
              saved['url'] == uri.toString() &&
              validator is String &&
              !validator.startsWith('W/')
          ? await partial.length()
          : 0;
      _client = _createClient()
        ..connectionTimeout = const Duration(seconds: 30)
        ..autoUncompress = false;
      var current = uri;
      HttpClientResponse? response;
      for (var redirects = 0; redirects <= 8; redirects++) {
        _checkCancelled();
        final request = await _client!
            .getUrl(current)
            .timeout(const Duration(seconds: 30));
        request.followRedirects = false;
        request.headers.set(HttpHeaders.acceptEncodingHeader, 'identity');
        if (offset > 0) {
          request.headers.set(HttpHeaders.rangeHeader, 'bytes=$offset-');
          request.headers.set(HttpHeaders.ifRangeHeader, validator as String);
        }
        response = await request.close().timeout(const Duration(seconds: 30));
        if (![301, 302, 303, 307, 308].contains(response.statusCode)) break;
        final location = response.headers.value(HttpHeaders.locationHeader);
        if (location == null)
          throw const HttpException(
            'The download redirect has no destination.',
          );
        final next = current.resolve(location);
        if (next.scheme != 'https' || next.userInfo.isNotEmpty)
          throw const HttpException('Insecure download redirect blocked.');
        await response.drain<void>().timeout(const Duration(seconds: 30));
        current = next;
      }
      final stream = response!;
      if (stream.statusCode == 416 && offset > 0) {
        // Clear stale resume state. A user retry will start from byte zero.
        if (await metadata.exists()) await metadata.delete();
        throw const HttpException(
          'The saved download range expired. Retry to start a fresh download.',
        );
      }
      if (stream.statusCode != 200 && stream.statusCode != 206) {
        throw HttpException(
          'Download failed (HTTP ${stream.statusCode}). Use a public, non-gated model URL.',
        );
      }
      if (stream.headers.value(HttpHeaders.contentEncodingHeader)
          case final String encoding when encoding != 'identity') {
        throw const HttpException(
          'Compressed model downloads are not supported.',
        );
      }
      if (stream.statusCode == 200) offset = 0;
      final contentRange = stream.headers.value(HttpHeaders.contentRangeHeader);
      if (stream.statusCode == 206) {
        if (offset > 0 &&
            stream.headers.value(HttpHeaders.etagHeader) != validator) {
          if (await metadata.exists()) await metadata.delete();
          throw const HttpException(
            'The remote model changed. Retry to start a fresh download.',
          );
        }
        final match = RegExp(
          r'^bytes (\d+)-(\d+)/(\d+)$',
        ).firstMatch(contentRange ?? '');
        if (match == null || int.parse(match[1]!) != offset)
          throw const HttpException(
            'The server returned an invalid download range.',
          );
        final end = int.parse(match[2]!);
        totalBytes = int.parse(match[3]!);
        if (end < offset ||
            end >= totalBytes! ||
            (stream.contentLength >= 0 &&
                stream.contentLength != end - offset + 1)) {
          throw const HttpException(
            'The server returned an inconsistent download size.',
          );
        }
      } else {
        totalBytes = stream.contentLength >= 0 ? stream.contentLength : null;
      }
      if ((totalBytes ?? 0) > maximumBytes)
        throw StateError('Models larger than 16 GiB are not supported.');
      await metadata.writeAsString(
        jsonEncode({
          'url': uri.toString(),
          'etag': stream.headers.value(HttpHeaders.etagHeader),
        }),
        flush: true,
      );
      receivedBytes = offset;
      _initialBytes = offset;
      final handle = await partial.open(
        mode: offset > 0 ? FileMode.append : FileMode.write,
      );
      try {
        await for (final chunk in stream.timeout(const Duration(seconds: 60))) {
          _checkCancelled();
          if (receivedBytes + chunk.length > maximumBytes ||
              (totalBytes != null &&
                  receivedBytes + chunk.length > totalBytes!)) {
            throw const HttpException(
              'The download exceeded its allowed size.',
            );
          }
          await handle.writeFrom(chunk);
          _progress(chunk.length);
        }
        await handle.flush();
      } finally {
        await handle.close();
      }
      _checkCancelled();
      if (totalBytes != null && receivedBytes != totalBytes)
        throw const HttpException('Download incomplete. Retry to resume.');
      await _verify(partial);
      await partial.rename(target.path);
      if (await metadata.exists()) await metadata.delete();
    } catch (_) {
      _checkCancelled();
      rethrow;
    } finally {
      _client?.close(force: true);
      _client = null;
      _finish();
    }
  }

  Future<void> delete(GgufFile model) async {
    if (busy) throw StateError('Wait for the current transfer to finish.');
    // Only files in this library can be removed, never a caller-supplied path.
    final name = model.name;
    final target = File('${directory.path}/$name');
    if (target.absolute.path != model.file.absolute.path ||
        !name.toLowerCase().endsWith('.gguf')) {
      throw ArgumentError('The model does not belong to this library.');
    }
    await target.delete();
    _emit();
  }

  void _finish() {
    busy = false;
    _clock.stop();
    bytesPerSecond = 0;
    _emit();
  }

  @override
  void dispose() {
    _disposed = true;
    cancel();
    super.dispose();
  }
}
