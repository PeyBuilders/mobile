import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:pey_app/core/di/injection_container.dart';
import 'package:pey_app/features/auth/presentation/pages/login_page.dart';
import 'package:pey_app/features/auth/presentation/pages/register_page.dart';
import 'package:pey_app/features/auth/presentation/pages/session_gate_page.dart';
import 'package:pey_app/features/home/presentation/pages/home_page.dart';
import 'package:pey_app/features/sales/presentation/pages/sale_detail_page.dart';
import 'package:pey_app/features/sales/presentation/viewmodels/sale_detail_view_model.dart';

class AppRouter {
  static const String gate = '/';
  static const String login = '/login';
  static const String register = '/register';
  static const String home = '/home';

  /// `arguments`: id de la venta (`int`).
  static const String saleDetail = '/sale';

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case gate:
        return MaterialPageRoute(settings: settings, builder: (_) => const SessionGatePage());
      case login:
        return MaterialPageRoute(settings: settings, builder: (_) => const LoginPage());
      case register:
        return MaterialPageRoute(settings: settings, builder: (_) => const RegisterPage());
      case home:
        return MaterialPageRoute(settings: settings, builder: (_) => const HomePage());
      case saleDetail:
        final saleId = settings.arguments;
        // En web, recargar en /sale llega sin id: se vuelve al inicio.
        if (saleId is! int) {
          return MaterialPageRoute(
            settings: const RouteSettings(name: gate),
            builder: (_) => const SessionGatePage(),
          );
        }
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => ChangeNotifierProvider(
            create: (_) => sl<SaleDetailViewModel>()..load(saleId),
            child: const SaleDetailPage(),
          ),
        );
      default:
        return MaterialPageRoute(settings: settings, builder: (_) => const LoginPage());
    }
  }
}
