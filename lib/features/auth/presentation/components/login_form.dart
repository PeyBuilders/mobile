import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'package:pey_app/core/router/app_router.dart';
import 'package:pey_app/core/theme/app_colors.dart';
import 'package:pey_app/core/shared/widgets/app_text_field.dart';
import 'package:pey_app/core/utils/validators.dart';

import '../viewmodels/auth_status.dart';
import 'auth_error.dart';
import 'auth_fields_theme.dart';
import 'auth_submit_button.dart';
import '../viewmodels/auth_view_model.dart';

class LoginForm extends StatefulWidget {
  const LoginForm({super.key});

  @override
  State<LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<LoginForm> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    // El teclado también envía: sin doble petición.
    if (context.read<AuthViewModel>().status == AuthStatus.loading) return;
    if (!_formKey.currentState!.validate()) return;
    await context.read<AuthViewModel>().login(
      email: _emailController.text.trim(),
      password: _passwordController.text,
    );
    if (!mounted) return;
    if (context.read<AuthViewModel>().isAuthenticated) {
      Navigator.of(context).pushNamedAndRemoveUntil(AppRouter.home, (_) => false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<AuthViewModel>();

    return AuthFieldsTheme(
      child: Form(
        key: _formKey,
        child: AutofillGroup(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppTextField(
                controller: _emailController,
                label: 'Correo electrónico',
                keyboardType: TextInputType.emailAddress,
                autofillHints: const [AutofillHints.email],
                validator: Validators.email,
              ),
              const SizedBox(height: 16),
              AppTextField(
                controller: _passwordController,
                label: 'Contraseña',
                obscureText: true,
                autofillHints: const [AutofillHints.password],
                textInputAction: TextInputAction.done,
                onSubmitted: _submit,
                validator: Validators.password,
              ),
              const SizedBox(height: 24),
              if (vm.status == AuthStatus.error) ...[
                AuthError(message: vm.errorMessage ?? ''),
                const SizedBox(height: 16),
              ],
              AuthSubmitButton(
                label: 'Iniciar sesión',
                onPressed: _submit,
                isLoading: vm.status == AuthStatus.loading,
              ),
              const SizedBox(height: 28),
              const Row(
                children: [
                  Expanded(child: Divider(color: AppColors.authEdge)),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    child: Text('o', style: TextStyle(color: AppColors.authMuted)),
                  ),
                  Expanded(child: Divider(color: AppColors.authEdge)),
                ],
              ),
              const SizedBox(height: 16),
              Wrap(
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  const Text(
                    '¿No tienes una cuenta?',
                    style: TextStyle(color: AppColors.authMuted),
                  ),
                  TextButton(
                    style: TextButton.styleFrom(foregroundColor: Colors.white),
                    onPressed: () => Navigator.pushNamed(context, AppRouter.register),
                    child: const Text('Regístrate'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
