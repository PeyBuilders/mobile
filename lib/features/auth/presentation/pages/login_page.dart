import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../components/auth_background.dart';
import '../components/auth_header.dart';
import '../components/login_form.dart';
import '../components/payment_animation.dart';

class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    // Proporcional a la pantalla para no empujar el botón fuera de vista.
    final animationHeight = (MediaQuery.sizeOf(context).height * 0.3).clamp(120.0, 270.0);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: AuthBackground(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          // Bienvenida arriba a la izquierda y formulario centrado en el resto;
          // todo se desplaza si no cabe (teclado abierto, texto grande).
          body: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 472),
                child: CustomScrollView(
                  slivers: [
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(26, 48, 26, 26),
                      sliver: SliverFillRemaining(
                        hasScrollBody: false,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const Align(
                              alignment: Alignment.centerLeft,
                              child: AuthHeader(
                                title: 'Bienvenido',
                                subtitle: 'Inicia sesión para continuar',
                              ),
                            ),
                            // La animación ocupa el espacio libre y se
                            // reduce en pantallas chicas.
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(vertical: 16),
                                child: Center(
                                  child: SizedBox(
                                    height: animationHeight,
                                    child: const FittedBox(child: PaymentAnimation()),
                                  ),
                                ),
                              ),
                            ),
                            const LoginForm(),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
