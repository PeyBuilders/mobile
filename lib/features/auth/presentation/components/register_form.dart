import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../core/router/app_router.dart';

import 'package:pey_app/core/shared/widgets/app_button.dart';
import 'package:pey_app/core/shared/widgets/app_text_field.dart';
import 'package:pey_app/core/utils/validators.dart';
import '../viewmodels/auth_status.dart';
import '../viewmodels/auth_view_model.dart';

class RegisterForm extends StatefulWidget {
  const RegisterForm({super.key});

  @override
  State<RegisterForm> createState() => _RegisterFormState();
}

class _RegisterFormState extends State<RegisterForm> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    await context.read<AuthViewModel>().register(
          name: _nameController.text.trim(),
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
            controller: _nameController,
            label: 'Nombre',
            validator: Validators.name,
          ),
          const SizedBox(height: 16),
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
            label: 'Registrarse',
            onPressed: _submit,
            isLoading: vm.status == AuthStatus.loading,
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('¿Ya tienes cuenta? Inicia sesión'),
          ),
        ],
      ),
    );
  }
}
