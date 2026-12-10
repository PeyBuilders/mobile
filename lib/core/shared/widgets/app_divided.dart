import 'package:material_ui/material_ui.dart';

import '../../theme/app_colors.dart';

/// Elemento de una lista plana: sin tarjeta, separado por una línea fina.
class AppDivided extends StatelessWidget {
  const AppDivided({super.key, required this.child, this.padding = 12});

  final Widget child;
  final double padding;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: padding),
        child: child,
      ),
    );
  }
}
