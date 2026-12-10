import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../core/router/app_router.dart';

import 'package:pey_app/core/shared/widgets/app_text_field.dart';
import 'package:pey_app/core/utils/validators.dart';

import '../viewmodels/auth_status.dart';
import '../viewmodels/auth_view_model.dart';
import 'auth_error.dart';
import 'auth_fields_theme.dart';
import 'auth_submit_button.dart';

class RegisterForm extends StatefulWidget {
  const RegisterForm({super.key});

  @override
  State<RegisterForm> createState() => _RegisterFormState();
}

class _RegisterFormState extends State<RegisterForm> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _secondNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _secondLastNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _secondNameController.dispose();
    _lastNameController.dispose();
    _secondLastNameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  String? _optional(TextEditingController controller) {
    final text = controller.text.trim();
    return text.isEmpty ? null : text;
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    await context.read<AuthViewModel>().register(
      name: _nameController.text.trim(),
      secondName: _optional(_secondNameController),
      lastName: _lastNameController.text.trim(),
      secondLastName: _optional(_secondLastNameController),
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
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppTextField(
              controller: _nameController,
              label: 'Nombre',
              validator: Validators.name,
              errorText: vm.fieldErrors['name'],
            ),
            const SizedBox(height: 16),
            AppTextField(
              controller: _secondNameController,
              label: 'Segundo nombre (opcional)',
              errorText: vm.fieldErrors['secondName'],
            ),
            const SizedBox(height: 16),
            AppTextField(
              controller: _lastNameController,
              label: 'Apellido',
              validator: Validators.lastName,
              errorText: vm.fieldErrors['lastName'],
            ),
            const SizedBox(height: 16),
            AppTextField(
              controller: _secondLastNameController,
              label: 'Segundo apellido (opcional)',
              errorText: vm.fieldErrors['secondLastName'],
            ),
            const SizedBox(height: 16),
            AppTextField(
              controller: _emailController,
              label: 'Correo',
              keyboardType: TextInputType.emailAddress,
              validator: Validators.email,
              errorText: vm.fieldErrors['email'],
            ),
            const SizedBox(height: 16),
            AppTextField(
              controller: _passwordController,
              label: 'Contraseña',
              obscureText: true,
              validator: Validators.newPassword,
              errorText: vm.fieldErrors['password'],
            ),
            const SizedBox(height: 24),
            if (vm.status == AuthStatus.error) ...[
              AuthError(message: vm.errorMessage ?? ''),
              const SizedBox(height: 16),
            ],
            AuthSubmitButton(
              label: 'Registrarse',
              onPressed: _submit,
              isLoading: vm.status == AuthStatus.loading,
            ),
            const SizedBox(height: 8),
            TextButton(
              style: TextButton.styleFrom(foregroundColor: Colors.white),
              onPressed: () => Navigator.pop(context),
              child: const Text('¿Ya tienes cuenta? Inicia sesión'),
            ),
          ],
        ),
      ),
    );
  }
}
