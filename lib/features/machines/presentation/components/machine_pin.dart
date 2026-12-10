import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';

/// Marcador de una expendedora: el color indica su conexión y la elegida se ve
/// más grande, en blanco.
class MachinePin extends StatelessWidget {
  const MachinePin({
    super.key,
    required this.name,
    required this.color,
    required this.selected,
    required this.tooltip,
    required this.onTap,
  });

  static const IconData icon = Icons.local_drink;

  final String name;
  final Color color;
  final bool selected;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final size = selected ? 52.0 : 42.0;
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Tooltip(
          message: tooltip,
          child: GestureDetector(
            onTap: onTap,
            child: Container(
              width: size,
              height: size,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: selected ? Colors.white : AppColors.surface,
                border: Border.all(color: color, width: 3),
                boxShadow: [BoxShadow(color: color.withValues(alpha: 0.55), blurRadius: 18)],
              ),
              child: Icon(icon, size: size * 0.5, color: selected ? AppColors.background : color),
            ),
          ),
        ),
        const SizedBox(height: 4),
        // El nombre ya va en la etiqueta del marcador para lectores de pantalla.
        ExcludeSemantics(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: selected ? Colors.white54 : AppColors.border),
            ),
            child: Text(
              name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textScaler: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.4),
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
            ),
          ),
        ),
      ],
    );
  }
}
