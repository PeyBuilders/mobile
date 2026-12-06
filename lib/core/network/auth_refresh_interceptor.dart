import 'package:dio/dio.dart';

/// Ante un 401 renueva la sesión con `POST /auth/refresh` una sola vez y
/// reintenta la petición. Si el servidor rechaza la renovación, avisa con
/// [onSessionExpired] una sola vez por sesión; las respuestas que lleguen
/// después de eso ya no renuevan ni avisan. Un error de red al renovar no
/// cierra la sesión: se propaga el error original.
class AuthRefreshInterceptor extends Interceptor {
  AuthRefreshInterceptor(this._dio, {required void Function() onSessionExpired})
    : _onSessionExpired = onSessionExpired;

  /// Marca una petición para que su 401 no dispare [onSessionExpired]
  /// (por ejemplo, la validación de sesión al abrir la app).
  static const String skipSessionExpiredKey = 'skipSessionExpired';

  static const String _retriedKey = 'authRetried';
  static const String _generationKey = 'authGeneration';
  static const Set<String> _noRefreshPaths = {'/auth/login', '/auth/register', '/auth/refresh'};
  static const Set<String> _sessionStartPaths = {'/auth/login', '/auth/register'};

  final Dio _dio;
  final void Function() _onSessionExpired;

  /// Sube con cada renovación o inicio de sesión exitosos.
  int _generation = 0;

  /// Última generación cuya sesión se dio por vencida.
  int _expiredGeneration = -1;
  Future<_RefreshResult>? _refreshing;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    options.extra.putIfAbsent(_generationKey, () => _generation);
    handler.next(options);
  }

  @override
  void onResponse(Response<dynamic> response, ResponseInterceptorHandler handler) {
    if (_sessionStartPaths.contains(response.requestOptions.path)) _generation++;
    handler.next(response);
  }

  @override
  Future<void> onError(DioException err, ErrorInterceptorHandler handler) async {
    final options = err.requestOptions;
    if (err.response?.statusCode != 401 || _noRefreshPaths.contains(options.path)) {
      return handler.next(err);
    }
    final requestGeneration = options.extra[_generationKey] as int? ?? _generation;
    if (requestGeneration <= _expiredGeneration) return handler.next(err);

    if (options.extra[_retriedKey] == true) {
      _expire(requestGeneration, options);
      return handler.next(err);
    }

    final result = requestGeneration < _generation ? _RefreshResult.refreshed : await _refresh();
    switch (result) {
      case _RefreshResult.networkError:
        return handler.next(err);
      case _RefreshResult.rejected:
        _expire(requestGeneration, options);
        return handler.next(err);
      case _RefreshResult.refreshed:
        options.extra[_retriedKey] = true;
        try {
          handler.resolve(await _dio.fetch<dynamic>(options));
        } on DioException catch (e) {
          handler.next(e);
        }
    }
  }

  Future<_RefreshResult> _refresh() =>
      _refreshing ??= _doRefresh().whenComplete(() => _refreshing = null);

  Future<_RefreshResult> _doRefresh() async {
    try {
      await _dio.post<dynamic>('/auth/refresh');
      _generation++;
      return _RefreshResult.refreshed;
    } on DioException catch (e) {
      final status = e.response?.statusCode;
      return status == 401 || status == 403 ? _RefreshResult.rejected : _RefreshResult.networkError;
    }
  }

  void _expire(int generation, RequestOptions options) {
    if (generation <= _expiredGeneration) return;
    _expiredGeneration = generation;
    if (options.extra[skipSessionExpiredKey] != true) _onSessionExpired();
  }
}

enum _RefreshResult { refreshed, rejected, networkError }
