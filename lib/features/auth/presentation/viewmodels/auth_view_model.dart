import 'package:flutter/foundation.dart';

import '../../../../core/errors/api_failure.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/usecases/get_current_user_usecase.dart';
import '../../domain/usecases/login_usecase.dart';
import '../../domain/usecases/logout_usecase.dart';
import '../../domain/usecases/register_usecase.dart';
import 'auth_status.dart';

class AuthViewModel extends ChangeNotifier {
  final LoginUseCase _loginUseCase;
  final RegisterUseCase _registerUseCase;
  final GetCurrentUserUseCase _getCurrentUserUseCase;
  final LogoutUseCase _logoutUseCase;

  AuthViewModel({
    required LoginUseCase loginUseCase,
    required RegisterUseCase registerUseCase,
    required GetCurrentUserUseCase getCurrentUserUseCase,
    required LogoutUseCase logoutUseCase,
  }) : _loginUseCase = loginUseCase,
       _registerUseCase = registerUseCase,
       _getCurrentUserUseCase = getCurrentUserUseCase,
       _logoutUseCase = logoutUseCase;

  AuthStatus _status = AuthStatus.idle;
  UserEntity? _user;
  String? _errorMessage;

  Map<String, String> _fieldErrors = const {};

  Map<String, String> get fieldErrors => _fieldErrors;
  AuthStatus get status => _status;
  UserEntity? get user => _user;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _status == AuthStatus.authenticated;

  Future<void> checkSession() async {
    _setLoading();
    try {
      _user = await _getCurrentUserUseCase();
    } catch (_) {
      _user = null;
    }
    _status = _user != null ? AuthStatus.authenticated : AuthStatus.unauthenticated;
    notifyListeners();
  }

  Future<void> login({required String email, required String password}) async {
    _setLoading();
    try {
      _user = await _loginUseCase(email: email, password: password);
      _status = AuthStatus.authenticated;
    } catch (e) {
      _setError(e, 'No se pudo iniciar sesión');
    }
    notifyListeners();
  }

  Future<void> register({
    required String name,
    String? secondName,
    required String lastName,
    String? secondLastName,
    required String email,
    required String password,
  }) async {
    _setLoading();
    try {
      _user = await _registerUseCase(
        name: name,
        secondName: secondName,
        lastName: lastName,
        secondLastName: secondLastName,
        email: email,
        password: password,
      );
      _status = AuthStatus.authenticated;
    } catch (e) {
      _setError(e, 'No se pudo crear la cuenta');
    }
    notifyListeners();
  }

  Future<void> logout() async {
    try {
      await _logoutUseCase();
    } catch (_) {
      // La sesión local se cierra aunque falle la red.
    }
    _user = null;
    _status = AuthStatus.unauthenticated;
    _errorMessage = null;
    notifyListeners();
  }

  String _messageOf(Object e, String fallback) => e is Failure ? e.message : fallback;

  void _setLoading() {
    _status = AuthStatus.loading;
    _errorMessage = null;
    _fieldErrors = const {};
    notifyListeners();
  }

  void _setError(Object e, String fallback) {
    _errorMessage = _messageOf(e, fallback);
    _fieldErrors = e is ApiFailure ? e.fieldErrors : const {};
    _status = AuthStatus.error;
  }
}
