import 'package:material_ui/material_ui.dart';

import '../../theme/app_colors.dart';
import '../../utils/formatters.dart';

class AppStaleBanner extends StatelessWidget {
  const AppStaleBanner({super.key, required this.lastUpdated});

  final DateTime? lastUpdated;

  @override
  Widget build(BuildContext context) {
    final time = lastUpdated == null ? '' : ' de ${Formatters.time(lastUpdated!)}';
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.warningContainer,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            const Icon(Icons.cloud_off_outlined, size: 20, color: AppColors.warning),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'Sin conexión, mostrando datos$time',
                style: const TextStyle(color: AppColors.warning, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
