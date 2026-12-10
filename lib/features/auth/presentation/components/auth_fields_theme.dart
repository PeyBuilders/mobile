import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';

/// Estilo de los campos en las pantallas de acceso.
class AuthFieldsTheme extends StatelessWidget {
  const AuthFieldsTheme({super.key, required this.child});

  final Widget child;

  static OutlineInputBorder _border(Color color) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(20),
    borderSide: BorderSide(color: color),
  );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Theme(
      data: theme.copyWith(
        inputDecorationTheme: theme.inputDecorationTheme.copyWith(
          fillColor: AppColors.authField,
          floatingLabelBehavior: FloatingLabelBehavior.never,
          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
          labelStyle: const TextStyle(color: AppColors.authMuted),
          suffixIconColor: Colors.white,
          enabledBorder: _border(AppColors.authEdge),
          focusedBorder: _border(AppColors.authMuted),
          errorBorder: _border(AppColors.danger),
          focusedErrorBorder: _border(AppColors.danger),
        ),
      ),
      child: child,
    );
  }
}
