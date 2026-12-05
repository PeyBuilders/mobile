import 'package:material_ui/material_ui.dart';

import '../components/register_form.dart';

class RegisterPage extends StatelessWidget {
  const RegisterPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Crear cuenta')),
      body: const Padding(
        padding: EdgeInsets.all(24),
        child: RegisterForm(),
      ),
    );
  }
}
