import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';

class AuthHeader extends StatelessWidget {
  const AuthHeader({super.key, required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(
            title,
            style: text.displaySmall?.copyWith(fontWeight: FontWeight.w700, color: Colors.white),
          ),
        ),
        Text(
          subtitle,
          style: text.titleMedium?.copyWith(
            fontWeight: FontWeight.w400,
            color: AppColors.authMuted,
          ),
        ),
      ],
    );
  }
}
