import 'package:material_ui/material_ui.dart';
import 'package:pey_app/features/auth/presentation/pages/login_page.dart';
import 'package:pey_app/features/auth/presentation/pages/register_page.dart';
import 'package:pey_app/features/auth/presentation/pages/session_gate_page.dart';

class AppRouter {
  static const String gate = '/';
  static const String login = '/login';
  static const String register = '/register';
  static const String home = '/home';

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case gate:
        return MaterialPageRoute(settings: settings, builder: (_) => const SessionGatePage());
      case login:
        return MaterialPageRoute(settings: settings, builder: (_) => const LoginPage());
      case register:
        return MaterialPageRoute(settings: settings, builder: (_) => const RegisterPage());
      case home:
        return MaterialPageRoute(settings: settings, builder: (_) => const Placeholder());
      default:
        return MaterialPageRoute(settings: settings, builder: (_) => const LoginPage());
    }
  }
}
