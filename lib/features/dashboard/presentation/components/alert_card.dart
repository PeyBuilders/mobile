import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/alert_entity.dart';
import '../../domain/entities/alert_type.dart';

class AlertCard extends StatelessWidget {
  const AlertCard({super.key, required this.alert, this.onTap});

  final AlertEntity alert;
  final VoidCallback? onTap;

  (IconData, Color, Color) get _style => switch (alert.type) {
    AlertType.paidNotDelivered => (
      Icons.error_outline,
      AppColors.danger,
      AppColors.dangerContainer,
    ),
    AlertType.outOfStock => (
      Icons.remove_shopping_cart_outlined,
      AppColors.danger,
      AppColors.dangerContainer,
    ),
    AlertType.machineOffline => (Icons.wifi_off, AppColors.danger, AppColors.dangerContainer),
    AlertType.lowStock => (
      Icons.inventory_2_outlined,
      AppColors.warning,
      AppColors.warningContainer,
    ),
    AlertType.unknown => (Icons.info_outline, AppColors.inkMuted, AppColors.neutralContainer),
  };

  @override
  Widget build(BuildContext context) {
    final (icon, fg, bg) = _style;
    return Semantics(
      button: onTap != null,
      child: Material(
        color: bg,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Row(
                children: [
                  ExcludeSemantics(child: Icon(icon, size: 20, color: fg)),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      alert.message,
                      style: TextStyle(color: fg, fontWeight: FontWeight.w600),
                    ),
                  ),
                  if (onTap != null) ExcludeSemantics(child: Icon(Icons.chevron_right, color: fg)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
