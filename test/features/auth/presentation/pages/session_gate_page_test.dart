import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:pey_app/core/router/app_router.dart';
import 'package:pey_app/features/auth/domain/entities/user_entity.dart';
import 'package:pey_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:pey_app/features/auth/domain/usecases/get_current_user_usecase.dart';
import 'package:pey_app/features/auth/domain/usecases/login_usecase.dart';
import 'package:pey_app/features/auth/domain/usecases/logout_usecase.dart';
import 'package:pey_app/features/auth/domain/usecases/register_usecase.dart';
import 'package:pey_app/features/auth/presentation/pages/login_page.dart';
import 'package:pey_app/features/auth/presentation/pages/session_gate_page.dart';
import 'package:pey_app/features/auth/presentation/viewmodels/auth_view_model.dart';

const _user = UserEntity(id: '1', email: 'a@b.mx', name: 'Ana');

class _FakeAuthRepository implements AuthRepository {
  _FakeAuthRepository(this.current);
  UserEntity? current;

  @override
  Future<UserEntity?> getCurrentUser() async => current;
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
  Future<void> logout() async {}
}

AuthViewModel _vm(UserEntity? current) {
  final repo = _FakeAuthRepository(current);
  return AuthViewModel(
    loginUseCase: LoginUseCase(repo),
    registerUseCase: RegisterUseCase(repo),
    getCurrentUserUseCase: GetCurrentUserUseCase(repo),
    logoutUseCase: LogoutUseCase(repo),
  );
}

Widget _app(Widget home, AuthViewModel vm) => ChangeNotifierProvider.value(
  value: vm,
  child: MaterialApp(
    home: home,
    routes: {
      AppRouter.home: (_) => const Text('HOME'),
      AppRouter.login: (_) => const Text('LOGIN'),
    },
  ),
);

void main() {
  testWidgets('con sesión válida va a Hoy', (tester) async {
    await tester.pumpWidget(_app(const SessionGatePage(), _vm(_user)));
    await tester.pumpAndSettle();
    expect(find.text('HOME'), findsOneWidget);
  });

  testWidgets('sin sesión va al login', (tester) async {
    await tester.pumpWidget(_app(const SessionGatePage(), _vm(null)));
    await tester.pumpAndSettle();
    expect(find.text('LOGIN'), findsOneWidget);
  });

  testWidgets('login exitoso navega a Hoy', (tester) async {
    await tester.pumpWidget(_app(const LoginPage(), _vm(null)));
    await tester.enterText(find.byType(TextFormField).at(0), 'a@b.mx');
    await tester.enterText(find.byType(TextFormField).at(1), 'secreto1');
    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();
    expect(find.text('HOME'), findsOneWidget);
  });
}
