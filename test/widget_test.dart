import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'package:pey_app/features/auth/domain/entities/user_entity.dart';
import 'package:pey_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:pey_app/features/auth/domain/usecases/get_current_user_usecase.dart';
import 'package:pey_app/features/auth/domain/usecases/login_usecase.dart';
import 'package:pey_app/features/auth/domain/usecases/logout_usecase.dart';
import 'package:pey_app/features/auth/domain/usecases/register_usecase.dart';
import 'package:pey_app/features/auth/presentation/pages/login_page.dart';
import 'package:pey_app/features/auth/presentation/viewmodels/auth_view_model.dart';

class _FakeAuthRepository implements AuthRepository {
  @override
  Future<UserEntity> login({required String email, required String password}) async {
    return const UserEntity(id: '1', email: 'test@test.com', name: 'Test');
  }

  @override
  Future<UserEntity> register({
    required String name,
    String? secondName,
    required String lastName,
    String? secondLastName,
    required String email,
    required String password,
  }) async {
    return const UserEntity(id: '1', email: 'test@test.com', name: 'Test');
  }

  @override
  Future<UserEntity?> getCurrentUser() async => null;

  @override
  Future<void> logout() async {}
}

AuthViewModel _buildViewModel() {
  final repo = _FakeAuthRepository();
  return AuthViewModel(
    loginUseCase: LoginUseCase(repo),
    registerUseCase: RegisterUseCase(repo),
    getCurrentUserUseCase: GetCurrentUserUseCase(repo),
    logoutUseCase: LogoutUseCase(repo),
  );
}

Widget _buildTestApp(Widget child, AuthViewModel vm) {
  return ChangeNotifierProvider.value(
    value: vm,
    child: MaterialApp(home: child),
  );
}

void main() {
  testWidgets('LoginPage renders email and password fields', (tester) async {
    await tester.pumpWidget(_buildTestApp(const LoginPage(), _buildViewModel()));

    expect(find.text('Bienvenido'), findsOneWidget);
    expect(find.text('Correo electrónico'), findsOneWidget);
    expect(find.text('Contraseña'), findsOneWidget);
    expect(find.text('Iniciar sesión'), findsOneWidget);
  });

  testWidgets('LoginPage shows error when fields are empty', (tester) async {
    await tester.pumpWidget(_buildTestApp(const LoginPage(), _buildViewModel()));

    await tester.tap(find.text('Iniciar sesión'));
    await tester.pump();

    expect(find.text('Ingresa tu correo'), findsOneWidget);
    expect(find.text('Ingresa tu contraseña'), findsOneWidget);
  });

  testWidgets('LoginPage shows register link', (tester) async {
    await tester.pumpWidget(_buildTestApp(const LoginPage(), _buildViewModel()));

    expect(find.text('Regístrate'), findsOneWidget);
  });
}
