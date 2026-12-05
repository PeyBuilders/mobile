import 'package:device_preview/device_preview.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'core/di/injection_container.dart';
import 'core/router/app_router.dart';
import 'core/router/navigation_service.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/presentation/viewmodels/auth_view_model.dart';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => sl<AuthViewModel>()),
      ],
      child: MaterialApp(
        title: 'Pey App',
        navigatorKey: NavigationService.navigatorKey,
        theme: AppTheme.light,
        locale: DevicePreview.locale(context),
        builder: DevicePreview.appBuilder,
        onGenerateRoute: AppRouter.onGenerateRoute,
        initialRoute: AppRouter.login,
      ),
    );
  }
}
