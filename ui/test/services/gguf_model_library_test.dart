import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:ui/services/gguf_model_library.dart';

final _uri = Uri.parse(
  'https://huggingface.co/team/model/resolve/main/model.gguf',
);
final _model = <int>[0x47, 0x47, 0x55, 0x46, 3, 0, 0, 0, ...List.filled(32, 0)];

void main() {
  late Directory root;
  late GgufModelLibrary library;

  setUp(() async {
    root = await Directory.systemTemp.createTemp('kinetix-model-test-');
    library = GgufModelLibrary(directory: Directory('${root.path}/models'));
  });
  tearDown(() async {
    library.dispose();
    await root.delete(recursive: true);
  });

  test(
    'accepts direct HTTPS GGUF URLs and rejects unsafe or credential URLs',
    () {
      expect(GgufModelLibrary.fileNameFor(_uri), 'model.gguf');
      for (final url in [
        'http://huggingface.co/a/resolve/main/model.gguf',
        'https://huggingface.co.evil.test/a/resolve/main/model.gguf',
        'https://user:password@huggingface.co/a/resolve/main/model.gguf',
        'https://huggingface.co/a/blob/main/model.gguf',
        'https://huggingface.co/a/resolve/main/%2Fmodel.gguf',
        'https://huggingface.co/a/resolve/main/model.exe',
        'https://huggingface.co/a/resolve/main/model.gguf?token=private',
      ]) {
        expect(
          () => GgufModelLibrary.fileNameFor(Uri.parse(url)),
          throwsFormatException,
          reason: url,
        );
      }
    },
  );

  test('checks GGUF magic and supported version without loading the model', () {
    expect(GgufModelLibrary.validHeader(_model), isTrue);
    expect(GgufModelLibrary.validHeader([71, 71, 85, 70, 2, 0, 0, 0]), isTrue);
    expect(
      GgufModelLibrary.validHeader([71, 71, 85, 70, 99, 0, 0, 0]),
      isFalse,
    );
    expect(
      GgufModelLibrary.validHeader(utf8.encode('<html>not a model')),
      isFalse,
    );
    expect(GgufModelLibrary.validHeader([]), isFalse);
  });

  test('imports, lists, rejects duplicates, and deletes real files', () async {
    final source = await File('${root.path}/model.gguf').writeAsBytes(_model);
    await library.importFile(source);
    final files = await library.installed();
    expect(files.single.name, 'model.gguf');
    expect(files.single.bytes, _model.length);
    expect(await files.single.file.readAsBytes(), _model);
    await expectLater(library.importFile(source), throwsStateError);
    expect(library.busy, isFalse);
    await library.delete(files.single);
    expect(await library.installed(), isEmpty);
    expect(await source.exists(), isTrue);
  });

  test('rejects corrupt imports without publishing a model', () async {
    final source = await File(
      '${root.path}/broken.gguf',
    ).writeAsString('<html>access denied</html>');
    await expectLater(library.importFile(source), throwsFormatException);
    expect(await library.installed(), isEmpty);
    expect(library.busy, isFalse);
  });

  test('delete cannot remove a file outside the library', () async {
    final source = await File('${root.path}/other.gguf').writeAsBytes(_model);
    await expectLater(
      library.delete(GgufFile(source, _model.length)),
      throwsArgumentError,
    );
    expect(await source.exists(), isTrue);
  });

  test(
    'downloads real byte stream and atomically publishes the completed file',
    () async {
      final client = _Client([
        _Response(200, _model, {'etag': '"v1"'}),
      ]);
      library.dispose();
      library = GgufModelLibrary(
        directory: Directory('${root.path}/models'),
        clientFactory: () => client,
      );
      await library.download(_uri);
      expect(
        await (await library.installed()).single.file.readAsBytes(),
        _model,
      );
      expect(library.receivedBytes, _model.length);
      expect(library.busy, isFalse);
      expect(
        await File('${library.directory.path}/model.gguf.part').exists(),
        isFalse,
      );
      expect(
        await File(
          '${library.directory.path}/model.gguf.download.json',
        ).exists(),
        isFalse,
      );
      expect(client.closed, isTrue);
    },
  );

  test('resumes only with a matching URL, range, and strong ETag', () async {
    final client = _Client([
      _Response(206, _model.sublist(12), {
        'etag': '"v1"',
        'content-range': 'bytes 12-${_model.length - 1}/${_model.length}',
      }),
    ]);
    library.dispose();
    library = GgufModelLibrary(
      directory: Directory('${root.path}/models'),
      clientFactory: () => client,
    );
    await library.directory.create();
    await File(
      '${library.directory.path}/model.gguf.part',
    ).writeAsBytes(_model.sublist(0, 12));
    await File(
      '${library.directory.path}/model.gguf.download.json',
    ).writeAsString(jsonEncode({'url': _uri.toString(), 'etag': '"v1"'}));
    await library.download(_uri);
    expect(client.requests.single.headers.value('range'), 'bytes=12-');
    expect(client.requests.single.headers.value('if-range'), '"v1"');
    expect(await (await library.installed()).single.file.readAsBytes(), _model);
  });

  test(
    'range ignored by server safely restarts instead of appending',
    () async {
      final client = _Client([
        _Response(200, _model, {'etag': '"v2"'}),
      ]);
      library.dispose();
      library = GgufModelLibrary(
        directory: Directory('${root.path}/models'),
        clientFactory: () => client,
      );
      await library.directory.create();
      await File(
        '${library.directory.path}/model.gguf.part',
      ).writeAsBytes([1, 2, 3]);
      await File(
        '${library.directory.path}/model.gguf.download.json',
      ).writeAsString(jsonEncode({'url': _uri.toString(), 'etag': '"v1"'}));
      await library.download(_uri);
      expect(
        await (await library.installed()).single.file.readAsBytes(),
        _model,
      );
    },
  );

  test(
    'blocks insecure redirects and never publishes HTTP error pages',
    () async {
      for (final response in [
        _Response(302, [], {'location': 'http://cdn.test/model.gguf'}),
        _Response(403, utf8.encode('Access denied'), {}),
        _Response(200, utf8.encode('<html>not a gguf model</html>'), {}),
      ]) {
        library.dispose();
        library = GgufModelLibrary(
          directory: Directory('${root.path}/models'),
          clientFactory: () => _Client([response]),
        );
        await expectLater(
          library.download(_uri),
          throwsA(anyOf(isA<HttpException>(), isA<FormatException>())),
        );
        expect(await library.installed(), isEmpty);
        expect(library.busy, isFalse);
      }
    },
  );

  test('cancellation closes transport and resets transfer state', () async {
    final stream = StreamController<List<int>>();
    final ready = Completer<void>();
    final client = _Client([
      _Response(200, [], {}, stream: stream.stream, ready: ready),
    ]);
    library.dispose();
    library = GgufModelLibrary(
      directory: Directory('${root.path}/models'),
      clientFactory: () => client,
    );
    final transfer = library.download(_uri);
    final assertion = expectLater(
      transfer,
      throwsA(isA<ModelTransferCancelled>()),
    );
    await ready.future;
    library.cancel();
    stream.add(_model);
    await stream.close();
    await assertion;
    expect(client.closed, isTrue);
    expect(library.busy, isFalse);
    expect(await library.installed(), isEmpty);
  });
}

class _Headers implements HttpHeaders {
  _Headers([Map<String, String> initial = const {}]) : values = {...initial};
  final Map<String, String> values;
  @override
  String? value(String name) => values[name.toLowerCase()];
  @override
  void set(String name, Object value, {bool preserveHeaderCase = false}) {
    values[name.toLowerCase()] = value.toString();
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Client implements HttpClient {
  _Client(this.responses);
  final List<_Response> responses;
  final requests = <_Request>[];
  bool closed = false;
  @override
  bool autoUncompress = true;
  @override
  Duration? connectionTimeout;
  @override
  Future<HttpClientRequest> getUrl(Uri url) async {
    final request = _Request(responses.removeAt(0));
    requests.add(request);
    return request;
  }

  @override
  void close({bool force = false}) {
    closed = true;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Request implements HttpClientRequest {
  _Request(this.response);
  final _Response response;
  @override
  final headers = _Headers();
  @override
  bool followRedirects = true;
  @override
  Future<HttpClientResponse> close() async => response;
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Response extends Stream<List<int>> implements HttpClientResponse {
  _Response(
    this.statusCode,
    this.bytes,
    Map<String, String> headers, {
    this.stream,
    this.ready,
  }) : headers = _Headers(headers);
  @override
  final int statusCode;
  final List<int> bytes;
  final Stream<List<int>>? stream;
  final Completer<void>? ready;
  @override
  final HttpHeaders headers;
  @override
  int get contentLength => stream == null ? bytes.length : -1;
  @override
  StreamSubscription<List<int>> listen(
    void Function(List<int>)? onData, {
    Function? onError,
    void Function()? onDone,
    bool? cancelOnError,
  }) {
    final subscription = (stream ?? Stream.value(bytes)).listen(
      onData,
      onError: onError,
      onDone: onDone,
      cancelOnError: cancelOnError,
    );
    ready?.complete();
    return subscription;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
