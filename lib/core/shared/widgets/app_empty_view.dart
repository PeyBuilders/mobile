import 'package:material_ui/material_ui.dart';

import '../../theme/app_colors.dart';

class AppEmptyView extends StatelessWidget {
  const AppEmptyView({super.key, required this.icon, required this.message});

  final IconData icon;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 24),
      child: Column(
        children: [
          Icon(icon, size: 36, color: AppColors.inkMuted),
          const SizedBox(height: 12),
          Text(
            message,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(color: AppColors.inkMuted),
          ),
        ],
      ),
    );
  }
}
