import 'package:dio/dio.dart';

/// Ante un 401 renueva la sesión con `POST /auth/refresh` una sola vez y
/// reintenta la petición. Si no se puede renovar, avisa con [onSessionExpired].
class AuthRefreshInterceptor extends Interceptor {
  AuthRefreshInterceptor(this._dio, {required void Function() onSessionExpired})
      : _onSessionExpired = onSessionExpired;

  /// Marca una petición para que su 401 no dispare [onSessionExpired]
  /// (por ejemplo, la validación de sesión al abrir la app).
  static const String skipSessionExpiredKey = 'skipSessionExpired';

  static const String _retriedKey = 'authRetried';
  static const String _generationKey = 'authGeneration';
  static const Set<String> _noRefreshPaths = {
    '/auth/login',
    '/auth/register',
    '/auth/refresh',
    '/auth/logout',
  };

  final Dio _dio;
  final void Function() _onSessionExpired;

  int _generation = 0;
  Future<bool>? _refreshing;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    options.extra.putIfAbsent(_generationKey, () => _generation);
    handler.next(options);
  }

  @override
  Future<void> onError(DioException err, ErrorInterceptorHandler handler) async {
    final options = err.requestOptions;
    if (err.response?.statusCode != 401 || _noRefreshPaths.contains(options.path)) {
      return handler.next(err);
    }
    if (options.extra[_retriedKey] == true) {
      _expire(options);
      return handler.next(err);
    }

    final requestGeneration = options.extra[_generationKey] as int? ?? _generation;
    final refreshed = requestGeneration < _generation || await _refresh();
    if (!refreshed) {
      _expire(options);
      return handler.next(err);
    }

    options.extra[_retriedKey] = true;
    try {
      handler.resolve(await _dio.fetch<dynamic>(options));
    } on DioException catch (e) {
      handler.next(e);
    }
  }

  Future<bool> _refresh() =>
      _refreshing ??= _doRefresh().whenComplete(() => _refreshing = null);

  Future<bool> _doRefresh() async {
    try {
      await _dio.post<dynamic>('/auth/refresh');
      _generation++;
      return true;
    } on DioException {
      return false;
    }
  }

  void _expire(RequestOptions options) {
    if (options.extra[skipSessionExpiredKey] != true) _onSessionExpired();
  }
}
