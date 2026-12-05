import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';

class SaleDetailRow extends StatelessWidget {
  const SaleDetailRow({super.key, required this.label, required this.value, this.copyLabel});

  final String label;
  final String value;

  /// Si se da, el valor se puede seleccionar y copiar (por ejemplo, la referencia CoDi).
  final String? copyLabel;

  Future<void> _copy(BuildContext context) async {
    await Clipboard.setData(ClipboardData(text: value));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text('Referencia copiada')));
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final valueStyle = text.bodyMedium?.copyWith(fontWeight: FontWeight.w600);
    return Padding(
      padding: EdgeInsets.symmetric(vertical: copyLabel == null ? 10 : 0),
      child: Row(
        children: [
          Expanded(
            child: Text(label, style: text.bodyMedium?.copyWith(color: AppColors.inkMuted)),
          ),
          Flexible(
            child: copyLabel == null
                ? Text(value, textAlign: TextAlign.end, style: valueStyle)
                : SelectableText(value, textAlign: TextAlign.end, style: valueStyle),
          ),
          if (copyLabel != null)
            IconButton(
              tooltip: copyLabel,
              icon: const Icon(Icons.copy, size: 20),
              onPressed: () => _copy(context),
            ),
        ],
      ),
    );
  }
}
