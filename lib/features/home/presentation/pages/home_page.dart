import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../core/router/app_router.dart';
import '../../../auth/presentation/viewmodels/auth_view_model.dart';
import '../../../dashboard/presentation/viewmodels/dashboard_view_model.dart';
import '../../../inventory/presentation/viewmodels/inventory_view_model.dart';
import '../../../sales/presentation/viewmodels/sales_view_model.dart';
import '../components/home_shell.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  Future<void> _logout(BuildContext context) async {
    await context.read<AuthViewModel>().logout();
    if (!context.mounted) return;
    Navigator.of(context).pushNamedAndRemoveUntil(AppRouter.login, (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => sl<DashboardViewModel>()),
        ChangeNotifierProvider(create: (_) => sl<SalesViewModel>()),
        ChangeNotifierProvider(create: (_) => sl<InventoryViewModel>()),
      ],
      child: Builder(builder: (context) => HomeShell(onLogout: () => _logout(context))),
    );
  }
}
