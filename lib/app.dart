import 'package:device_preview/device_preview.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'core/di/injection_container.dart';
import 'core/router/app_router.dart';
import 'core/router/navigation_service.dart';
import 'core/shared/widgets/app_spotlight.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/presentation/viewmodels/auth_view_model.dart';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [ChangeNotifierProvider(create: (_) => sl<AuthViewModel>())],
      child: MaterialApp(
        title: 'Panel de la máquina',
        navigatorKey: NavigationService.navigatorKey,
        theme: AppTheme.dark,
        locale: DevicePreview.locale(context),
        builder: (context, child) => AppSpotlight(child: DevicePreview.appBuilder(context, child)),
        onGenerateRoute: AppRouter.onGenerateRoute,
        initialRoute: AppRouter.gate,
      ),
    );
  }
}
