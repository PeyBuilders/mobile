import 'package:material_ui/material_ui.dart';

import '../components/login_form.dart';

class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Iniciar sesión')),
      body: const Padding(
        padding: EdgeInsets.all(24),
        child: LoginForm(),
      ),
    );
  }
}
