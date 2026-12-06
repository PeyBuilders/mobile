import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pey_app/core/errors/failures.dart';
import 'package:pey_app/core/network/auth_refresh_interceptor.dart';
import 'package:pey_app/core/router/app_router.dart';
import 'package:pey_app/core/shared/viewmodels/load_status.dart';
import 'package:pey_app/features/auth/data/datasources/auth_remote_datasource_impl.dart';
import 'package:pey_app/features/auth/domain/entities/user_entity.dart';
import 'package:pey_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:pey_app/features/auth/domain/usecases/get_current_user_usecase.dart';
import 'package:pey_app/features/auth/domain/usecases/login_usecase.dart';
import 'package:pey_app/features/auth/domain/usecases/logout_usecase.dart';
import 'package:pey_app/features/auth/domain/usecases/register_usecase.dart';
import 'package:pey_app/features/auth/presentation/viewmodels/auth_view_model.dart';
import 'package:pey_app/features/dashboard/domain/entities/dashboard_summary_entity.dart';
import 'package:pey_app/features/dashboard/domain/repositories/dashboard_repository.dart';
import 'package:pey_app/features/dashboard/domain/usecases/get_today_summary_usecase.dart';
import 'package:pey_app/features/dashboard/presentation/viewmodels/dashboard_view_model.dart';

/// Responde según la ruta; `null` en la cola simula un error de red.
class _Adapter implements HttpClientAdapter {
  _Adapter(this.script, {this.delay = Duration.zero});
  final Map<String, List<int?>> script;
  final Duration delay;
  final Map<String, int> calls = {};

  @override
  Future<ResponseBody> fetch(RequestOptions o, Stream<Uint8List>? s, Future<void>? c) async {
    calls[o.path] = (calls[o.path] ?? 0) + 1;
    await Future<void>.delayed(delay);
    final queue = script[o.path]!;
    final status = queue.length > 1 ? queue.removeAt(0) : queue.first;
    if (status == null) {
      throw DioException.connectionError(requestOptions: o, reason: 'sin red');
    }
    return ResponseBody.fromString(
      '{"message": "Credenciales inválidas", "id": 1, "email": "a@b.mx", "name": "Ana"}',
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

Dio _dio(_Adapter adapter, void Function() onExpired) {
  final dio = Dio(BaseOptions(baseUrl: 'http://test/api'))..httpClientAdapter = adapter;
  dio.interceptors.add(AuthRefreshInterceptor(dio, onSessionExpired: onExpired));
  return dio;
}

class _FailingLoginRepo implements AuthRepository {
  @override
  Future<UserEntity> login({required String email, required String password}) async =>
      throw const AuthFailure('Credenciales inválidas');
  @override
  Future<UserEntity> register({
    required String name,
    required String email,
    required String password,
  }) async => throw const AuthFailure('x');
  @override
  Future<UserEntity?> getCurrentUser() async => null;
  @override
  Future<void> logout() async {}
}

class _AlwaysFailingDashboard implements DashboardRepository {
  @override
  Future<DashboardSummaryEntity> getTodaySummary() async =>
      throw const ServerFailure('Sin conexión');
}

void main() {
  test('refresh fallido con varias peticiones a la vez avisa una sola vez', () async {
    final adapter = _Adapter({
      '/lanes': [401],
      '/sales': [401],
      '/dashboard/today': [401],
      '/auth/refresh': [401],
    }, delay: const Duration(milliseconds: 10));
    var expired = 0;
    final dio = _dio(adapter, () => expired++);

    await Future.wait([
      dio.get('/lanes').catchError((_) => Response(requestOptions: RequestOptions())),
      dio.get('/sales').catchError((_) => Response(requestOptions: RequestOptions())),
    ]);
    // Una respuesta lenta que llega después ya no renueva ni navega.
    await dio.get('/dashboard/today').catchError((_) => Response(requestOptions: RequestOptions()));

    expect(expired, 1);
    expect(adapter.calls['/auth/refresh'], 1);
  });

  test('tras un login exitoso se vuelve a poder renovar y avisar', () async {
    final adapter = _Adapter({
      '/lanes': [401],
      '/auth/refresh': [401],
      '/auth/login': [200],
    });
    var expired = 0;
    final dio = _dio(adapter, () => expired++);

    await dio.get('/lanes').catchError((_) => Response(requestOptions: RequestOptions()));
    await dio.post('/auth/login');
    await dio.get('/lanes').catchError((_) => Response(requestOptions: RequestOptions()));

    expect(expired, 2);
  });

  test('un error de red al renovar no manda al login', () async {
    final adapter = _Adapter({
      '/lanes': [401],
      '/auth/refresh': [null],
    });
    var expired = 0;
    final dio = _dio(adapter, () => expired++);

    await expectLater(dio.get('/lanes'), throwsA(isA<DioException>()));
    expect(expired, 0);
  });

  test('logout borra la sesión local aunque el servidor responda error', () async {
    final adapter = _Adapter({
      '/auth/logout': [500],
    });
    var cleared = 0;
    final datasource = AuthRemoteDatasourceImpl(
      _dio(adapter, () {}),
      clearSession: () async => cleared++,
    );

    await datasource.logout().catchError((_) {});

    expect(cleared, 1);
  });

  test('el login muestra el mensaje del error, no "Instance of"', () async {
    final repo = _FailingLoginRepo();
    final vm = AuthViewModel(
      loginUseCase: LoginUseCase(repo),
      registerUseCase: RegisterUseCase(repo),
      getCurrentUserUseCase: GetCurrentUserUseCase(repo),
      logoutUseCase: LogoutUseCase(repo),
    );

    await vm.login(email: 'a@b.mx', password: 'secreto1');

    expect(vm.errorMessage, 'Credenciales inválidas');
  });

  test('la ruta del detalle sin id no truena (recarga en web)', () {
    expect(
      () => AppRouter.onGenerateRoute(const RouteSettings(name: AppRouter.saleDetail)),
      returnsNormally,
    );
  });

  test('sin datos, la consulta periódica no cambia el error por "cargando"', () async {
    final vm = DashboardViewModel(
      getTodaySummary: GetTodaySummaryUseCase(_AlwaysFailingDashboard()),
    );
    await vm.refresh();
    final seen = <LoadStatus>[];
    vm.addListener(() => seen.add(vm.status));

    await vm.refresh();

    expect(seen, isNot(contains(LoadStatus.loading)));
    expect(vm.status, LoadStatus.error);
  });
}
