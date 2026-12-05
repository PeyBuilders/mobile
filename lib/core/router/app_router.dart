import 'package:material_ui/material_ui.dart';
import 'package:pey_app/features/auth/presentation/pages/login_page.dart';
import 'package:pey_app/features/auth/presentation/pages/register_page.dart';

class AppRouter {
  static const String login = '/login';
  static const String register = '/register';

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case login:
        return MaterialPageRoute(builder: (_) => const LoginPage());
      case register:
        return MaterialPageRoute(builder: (_) => const RegisterPage());
      default:
        return MaterialPageRoute(builder: (_) => const LoginPage());
    }
  }
}
