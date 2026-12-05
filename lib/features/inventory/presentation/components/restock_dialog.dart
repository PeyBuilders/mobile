import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/validators.dart';
import '../../domain/entities/lane_entity.dart';

/// Pide cuántas piezas quedaron en el carril. Devuelve el número o `null`.
class RestockDialog extends StatefulWidget {
  const RestockDialog({super.key, required this.lane});

  final LaneEntity lane;

  @override
  State<RestockDialog> createState() => _RestockDialogState();
}

class _RestockDialogState extends State<RestockDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _controller = TextEditingController(
    text: '${widget.lane.capacity}',
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).pop(int.parse(_controller.text.trim()));
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Recargar carril ${widget.lane.number}'),
      content: Form(
        key: _formKey,
        child: TextFormField(
          controller: _controller,
          autofocus: true,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9 -]'))],
          decoration: InputDecoration(
            labelText: 'Piezas en el carril',
            helperText: 'Capacidad: ${widget.lane.capacity}',
          ),
          validator: (value) => Validators.stock(value, widget.lane.capacity),
          onFieldSubmitted: (_) => _save(),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancelar')),
        FilledButton(onPressed: _save, child: const Text('Guardar')),
      ],
    );
  }
}
