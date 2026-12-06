import 'package:material_ui/material_ui.dart';

import 'app_router.dart';

class NavigationService {
  NavigationService._();

  static final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

  static void goToLogin() {
    navigatorKey.currentState?.pushNamedAndRemoveUntil(AppRouter.login, (_) => false);
  }
}
