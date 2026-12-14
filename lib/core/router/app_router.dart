import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:pey_app/core/di/injection_container.dart';
import 'package:pey_app/core/shared/viewmodels/polling_view_model.dart';
import 'package:pey_app/features/auth/presentation/pages/login_page.dart';
import 'package:pey_app/features/auth/presentation/pages/register_page.dart';
import 'package:pey_app/features/auth/presentation/pages/session_gate_page.dart';
import 'package:pey_app/features/home/presentation/pages/home_page.dart';
import 'package:pey_app/features/inventory/presentation/pages/movements_page.dart';
import 'package:pey_app/features/inventory/presentation/viewmodels/movements_view_model.dart';
import 'package:pey_app/features/machines/presentation/pages/machine_events_page.dart';
import 'package:pey_app/features/machines/presentation/pages/machines_page.dart';
import 'package:pey_app/features/machines/presentation/viewmodels/machine_events_view_model.dart';
import 'package:pey_app/features/machines/presentation/viewmodels/machines_view_model.dart';
import 'package:pey_app/features/notifications/presentation/pages/notifications_page.dart';
import 'package:pey_app/features/notifications/presentation/viewmodels/notifications_view_model.dart';
import 'package:pey_app/features/products/presentation/pages/products_page.dart';
import 'package:pey_app/features/products/presentation/viewmodels/products_view_model.dart';
import 'package:pey_app/features/profile/presentation/pages/profile_page.dart';
import 'package:pey_app/features/profile/presentation/viewmodels/profile_view_model.dart';
import 'package:pey_app/features/refunds/presentation/pages/refunds_page.dart';
import 'package:pey_app/features/refunds/presentation/viewmodels/refunds_view_model.dart';
import 'package:pey_app/features/sales/domain/entities/sale_entity.dart';
import 'package:pey_app/features/sales/presentation/pages/sale_detail_page.dart';
import 'package:pey_app/features/recommendations/presentation/pages/recommendation_page.dart';
import 'package:pey_app/features/recommendations/presentation/viewmodels/recommendation_view_model.dart';
import 'package:pey_app/features/machines/presentation/pages/machine_viewers_page.dart';
import 'package:pey_app/features/machines/presentation/viewmodels/machine_viewers_view_model.dart';
import 'package:pey_app/features/sales/presentation/pages/product_sales_page.dart';
import 'package:pey_app/features/sales/presentation/viewmodels/product_sales_view_model.dart';

import 'package:pey_app/core/utils/geo_point.dart';
import 'package:pey_app/features/machines/presentation/components/location_picker.dart';

import 'navigation_service.dart';

class AppRouter {
  static const String gate = '/';
  static const String login = '/login';
  static const String register = '/register';
  static const String home = '/home';
  static const String machines = '/machines';
  static const String products = '/products';
  static const String refunds = '/refunds';
  static const String notifications = '/notifications';

  /// `arguments`: la venta (`SaleEntity`).
  static const String saleDetail = '/sale';

  /// `arguments`: `({int machineId, int laneId})`.
  static const String movements = '/movements';

  /// `arguments`: id de la máquina (`int`).
  static const String machineEvents = '/machine-events';

  /// `arguments`: id de la máquina (`int`).
  static const String machineViewers = '/machine-viewers';

  /// `arguments`: id de la máquina (`int`).
  static const String productSales = '/product-sales';

  /// `arguments`: id de la máquina (`int`).
  static const String recommendation = '/recommendation';

  /// `arguments`: si se puede editar (`bool`).
  static const String profile = '/profile';

  /// `arguments`: ubicación actual (`GeoPoint?`). Regresa la elegida.
  static const String locationPicker = '/location';

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    final arguments = settings.arguments;
    Widget? page;
    switch (settings.name) {
      case gate:
        page = const SessionGatePage();
      case login:
        page = const LoginPage();
      case register:
        page = const RegisterPage();
      case home:
        page = const HomePage();
      case saleDetail when arguments is SaleEntity:
        page = SaleDetailPage(sale: arguments);
      case movements when arguments is ({int machineId, int laneId}):
        page = _withViewModel(
          () => sl<MovementsViewModel>(param1: arguments.machineId, param2: arguments.laneId),
          const MovementsPage(),
        );
      case machines:
        page = _withViewModel(
          () => sl<MachinesViewModel>(),
          Builder(
            builder: (context) => MachinesPage(
              onPickLocation: (current) async =>
                  await Navigator.of(context).pushNamed(locationPicker, arguments: current)
                      as GeoPoint?,
              onOpenEvents: (id) => Navigator.of(context).pushNamed(machineEvents, arguments: id),
              onOpenViewers: (id) => Navigator.of(context).pushNamed(machineViewers, arguments: id),
            ),
          ),
        );
      case machineEvents when arguments is int:
        page = _withViewModel(
          () => sl<MachineEventsViewModel>(param1: arguments),
          const MachineEventsPage(),
        );
      case machineViewers when arguments is int:
        page = _withViewModel(
          () => sl<MachineViewersViewModel>(param1: arguments),
          const MachineViewersPage(),
        );
      case productSales when arguments is int:
        page = _withViewModel(
          () => sl<ProductSalesViewModel>(param1: arguments),
          const ProductSalesPage(),
        );
      case recommendation when arguments is int:
        page = ChangeNotifierProvider(
          create: (_) => sl<RecommendationViewModel>(param1: arguments),
          child: const RecommendationPage(),
        );
      case locationPicker:
        page = LocationPicker(initial: arguments as GeoPoint?);
      case products:
        page = _withViewModel(() => sl<ProductsViewModel>(), const ProductsPage());
      case refunds:
        page = _withViewModel(() => sl<RefundsViewModel>(), const RefundsPage());
      case notifications:
        page = _withViewModel(() => sl<NotificationsViewModel>(), const NotificationsPage());
      case profile:
        page = _withViewModel(
          () => sl<ProfileViewModel>(),
          ProfilePage(canEdit: arguments == true, onDeleted: NavigationService.goToLogin),
        );
    }
    // En web, recargar una pantalla con argumentos llega sin ellos.
    return MaterialPageRoute(
      settings: page == null ? const RouteSettings(name: gate) : settings,
      builder: (_) => page ?? const SessionGatePage(),
    );
  }

  static Widget _withViewModel<T extends PollingViewModel<Object?>>(
    T Function() create,
    Widget child,
  ) => ChangeNotifierProvider<T>(create: (_) => create()..refresh(), child: child);
}
