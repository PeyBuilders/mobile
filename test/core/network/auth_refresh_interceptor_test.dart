import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pey_app/core/network/auth_refresh_interceptor.dart';

/// Responde según la ruta con una cola de códigos de estado.
class _ScriptedAdapter implements HttpClientAdapter {
  _ScriptedAdapter(this.script, {this.refreshDelay = Duration.zero});

  final Map<String, List<int>> script;
  final Duration refreshDelay;
  final Map<String, int> calls = {};

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final path = options.path;
    calls[path] = (calls[path] ?? 0) + 1;
    if (path == '/auth/refresh') await Future<void>.delayed(refreshDelay);
    final queue = script[path]!;
    final status = queue.length > 1 ? queue.removeAt(0) : queue.first;
    return ResponseBody.fromString(
      '{"ok": $status}',
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

Dio _dio(_ScriptedAdapter adapter, void Function() onExpired) {
  final dio = Dio(BaseOptions(baseUrl: 'http://test/api'));
  dio.httpClientAdapter = adapter;
  dio.interceptors.add(AuthRefreshInterceptor(dio, onSessionExpired: onExpired));
  return dio;
}

void main() {
  test('401 → refresh → reintenta y devuelve 200', () async {
    final adapter = _ScriptedAdapter({
      '/lanes': [401, 200],
      '/auth/refresh': [200],
    });
    var expired = 0;
    final response = await _dio(adapter, () => expired++).get('/lanes');

    expect(response.statusCode, 200);
    expect(adapter.calls['/auth/refresh'], 1);
    expect(adapter.calls['/lanes'], 2);
    expect(expired, 0);
  });

  test('refresh falla → onSessionExpired y propaga el error', () async {
    final adapter = _ScriptedAdapter({
      '/lanes': [401],
      '/auth/refresh': [401],
    });
    var expired = 0;
    final dio = _dio(adapter, () => expired++);

    await expectLater(dio.get('/lanes'), throwsA(isA<DioException>()));
    expect(expired, 1);
    expect(adapter.calls['/auth/refresh'], 1);
  });

  test('401 en /auth/login no intenta refresh', () async {
    final adapter = _ScriptedAdapter({
      '/auth/login': [401],
      '/auth/refresh': [200],
    });
    final dio = _dio(adapter, () {});

    await expectLater(dio.post('/auth/login'), throwsA(isA<DioException>()));
    expect(adapter.calls['/auth/refresh'], isNull);
  });

  test('dos 401 simultáneos hacen un solo refresh', () async {
    final adapter = _ScriptedAdapter(
      {
        '/lanes': [401, 200],
        '/sales': [401, 200],
        '/auth/refresh': [200],
      },
      refreshDelay: const Duration(milliseconds: 50),
    );
    final dio = _dio(adapter, () {});

    final results = await Future.wait([dio.get('/lanes'), dio.get('/sales')]);

    expect(results.map((r) => r.statusCode), [200, 200]);
    expect(adapter.calls['/auth/refresh'], 1);
  });

  test('si el reintento vuelve a dar 401 se cierra la sesión', () async {
    final adapter = _ScriptedAdapter({
      '/lanes': [401],
      '/auth/refresh': [200],
    });
    var expired = 0;
    final dio = _dio(adapter, () => expired++);

    await expectLater(dio.get('/lanes'), throwsA(isA<DioException>()));
    expect(expired, 1);
    expect(adapter.calls['/auth/refresh'], 1);
  });

  test('con skipSessionExpired no avisa de sesión vencida', () async {
    final adapter = _ScriptedAdapter({
      '/auth/me': [401],
      '/auth/refresh': [401],
    });
    var expired = 0;
    final dio = _dio(adapter, () => expired++);

    await expectLater(
      dio.get('/auth/me', options: Options(extra: {AuthRefreshInterceptor.skipSessionExpiredKey: true})),
      throwsA(isA<DioException>()),
    );
    expect(adapter.calls['/auth/refresh'], 1);
    expect(expired, 0);
  });
}
