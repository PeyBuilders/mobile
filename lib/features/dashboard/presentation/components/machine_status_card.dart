import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../domain/entities/machine_status_entity.dart';

class MachineStatusCard extends StatelessWidget {
  const MachineStatusCard({super.key, required this.machine});

  final MachineStatusEntity machine;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final color = machine.online ? AppColors.success : AppColors.danger;
    final lastSeen = machine.lastSeenAt;
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Row(
          children: [
            ExcludeSemantics(
              child: Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                machine.online ? 'Máquina en línea' : 'Máquina desconectada',
                style: text.titleSmall?.copyWith(fontWeight: FontWeight.w600, color: color),
              ),
            ),
            if (lastSeen != null)
              Flexible(
                child: Text(
                  'Última señal ${Formatters.time(lastSeen)}',
                  textAlign: TextAlign.end,
                  style: text.bodySmall?.copyWith(color: AppColors.inkMuted),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
