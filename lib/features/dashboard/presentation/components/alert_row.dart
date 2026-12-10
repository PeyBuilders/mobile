import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';

/// Aviso urgente en una línea, sin tarjeta.
class AlertRow extends StatelessWidget {
  const AlertRow({super.key, required this.message, required this.icon, this.onTap});

  final String message;
  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            Icon(icon, color: AppColors.danger, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(color: AppColors.danger, fontWeight: FontWeight.w600),
              ),
            ),
            if (onTap != null) const Icon(Icons.chevron_right, color: AppColors.danger),
          ],
        ),
      ),
    );
  }
}
