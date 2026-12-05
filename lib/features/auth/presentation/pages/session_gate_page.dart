import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../core/router/app_router.dart';
import '../components/session_gate.dart';
import '../viewmodels/auth_view_model.dart';

/// Primera pantalla: valida la sesión guardada y manda a Hoy o al login.
class SessionGatePage extends StatelessWidget {
  const SessionGatePage({super.key});

  @override
  Widget build(BuildContext context) {
    return SessionGate(
      onResolved: (authenticated) =>
          Navigator.of(context)
              .pushReplacementNamed(authenticated ? AppRouter.home : AppRouter.login),
      check: () async {
        final vm = context.read<AuthViewModel>();
        await vm.checkSession();
        return vm.isAuthenticated;
      },
    );
  }
}
