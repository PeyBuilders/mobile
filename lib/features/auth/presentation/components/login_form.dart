import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'package:pey_app/core/router/app_router.dart';
import 'package:pey_app/core/shared/widgets/app_button.dart';
import 'package:pey_app/core/shared/widgets/app_text_field.dart';
import 'package:pey_app/core/utils/validators.dart';
import '../viewmodels/auth_status.dart';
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

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppTextField(
            controller: _emailController,
            label: 'Correo',
            keyboardType: TextInputType.emailAddress,
            validator: Validators.email,
          ),
          const SizedBox(height: 16),
          AppTextField(
            controller: _passwordController,
            label: 'Contraseña',
            obscureText: true,
            validator: Validators.password,
          ),
          const SizedBox(height: 24),
          if (vm.status == AuthStatus.error)
            Text(
              vm.errorMessage ?? '',
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          const SizedBox(height: 8),
          AppButton(
            label: 'Entrar',
            onPressed: _submit,
            isLoading: vm.status == AuthStatus.loading,
          ),
          TextButton(
            onPressed: () => Navigator.pushNamed(context, AppRouter.register),
            child: const Text('¿No tienes cuenta? Regístrate'),
          ),
        ],
      ),
    );
  }
}
