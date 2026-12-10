import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/machine_key_entity.dart';

/// Muestra la clave del ESP32, que no se puede volver a consultar.
class MachineKeyDialog extends StatefulWidget {
  const MachineKeyDialog({super.key, required this.machineKey});

  final MachineKeyEntity machineKey;

  @override
  State<MachineKeyDialog> createState() => _MachineKeyDialogState();
}

class _MachineKeyDialogState extends State<MachineKeyDialog> {
  bool _copied = false;

  Future<void> _copy() async {
    await Clipboard.setData(ClipboardData(text: widget.machineKey.apiKey));
    if (mounted) setState(() => _copied = true);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: AlertDialog(
        title: Text('Clave de ${widget.machineKey.machineName}'),
        scrollable: true,
        content: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Cópiala ahora: no se podrá ver de nuevo.'),
            const SizedBox(height: 12),
            SelectableText(
              widget.machineKey.apiKey,
              style: const TextStyle(fontFamily: 'monospace', fontWeight: FontWeight.w600),
            ),
          ],
        ),
        actions: [
          TextButton.icon(
            onPressed: _copy,
            icon: Icon(_copied ? Icons.check : Icons.copy),
            label: Text(_copied ? 'Copiada' : 'Copiar'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Ya la guardé'),
          ),
        ],
      ),
    );
  }
}
