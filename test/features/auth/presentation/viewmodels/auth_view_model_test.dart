import 'package:flutter_test/flutter_test.dart';
import 'package:pey_app/features/auth/domain/entities/user_entity.dart';
import 'package:pey_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:pey_app/features/auth/domain/usecases/get_current_user_usecase.dart';
import 'package:pey_app/features/auth/domain/usecases/login_usecase.dart';
import 'package:pey_app/features/auth/domain/usecases/logout_usecase.dart';
import 'package:pey_app/features/auth/domain/usecases/register_usecase.dart';
import 'package:pey_app/features/auth/presentation/viewmodels/auth_status.dart';
import 'package:pey_app/features/auth/presentation/viewmodels/auth_view_model.dart';

const _user = UserEntity(id: '1', email: 'a@b.mx', name: 'Ana');

class _FakeAuthRepository implements AuthRepository {
  _FakeAuthRepository({this.current, this.fail = false});

  final UserEntity? current;
  final bool fail;
  int logoutCalls = 0;

  @override
  Future<UserEntity?> getCurrentUser() async {
    if (fail) throw Exception('sin red');
    return current;
  }

  @override
  Future<UserEntity> login({required String email, required String password}) async => _user;

  @override
  Future<UserEntity> register({
    required String name,
    String? secondName,
    required String lastName,
    String? secondLastName,
    required String email,
    required String password,
  }) async => _user;

  @override
  Future<void> logout() async => logoutCalls++;
}

AuthViewModel _vm(_FakeAuthRepository repo) => AuthViewModel(
  loginUseCase: LoginUseCase(repo),
  registerUseCase: RegisterUseCase(repo),
  getCurrentUserUseCase: GetCurrentUserUseCase(repo),
  logoutUseCase: LogoutUseCase(repo),
);

void main() {
  test('checkSession con usuario → authenticated', () async {
    final vm = _vm(_FakeAuthRepository(current: _user));
    await vm.checkSession();
    expect(vm.status, AuthStatus.authenticated);
    expect(vm.user?.name, 'Ana');
  });

  test('checkSession sin usuario → unauthenticated', () async {
    final vm = _vm(_FakeAuthRepository());
    await vm.checkSession();
    expect(vm.status, AuthStatus.unauthenticated);
  });

  test('checkSession con error de red → unauthenticated', () async {
    final vm = _vm(_FakeAuthRepository(fail: true));
    await vm.checkSession();
    expect(vm.status, AuthStatus.unauthenticated);
  });

  test('logout llama al repositorio y limpia el usuario', () async {
    final repo = _FakeAuthRepository(current: _user);
    final vm = _vm(repo);
    await vm.checkSession();
    await vm.logout();
    expect(repo.logoutCalls, 1);
    expect(vm.user, isNull);
    expect(vm.status, AuthStatus.unauthenticated);
  });
}
