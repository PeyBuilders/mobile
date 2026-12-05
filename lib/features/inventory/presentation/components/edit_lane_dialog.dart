import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/validators.dart';
import '../../domain/entities/lane_entity.dart';

/// Edita producto y precio. Devuelve `(nombre, precio)` o `null`.
class EditLaneDialog extends StatefulWidget {
  const EditLaneDialog({super.key, required this.lane});

  final LaneEntity lane;

  @override
  State<EditLaneDialog> createState() => _EditLaneDialogState();
}

class _EditLaneDialogState extends State<EditLaneDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name = TextEditingController(text: widget.lane.productName);
  late final TextEditingController _price = TextEditingController(
    text: widget.lane.price.toStringAsFixed(2),
  );

  @override
  void dispose() {
    _name.dispose();
    _price.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).pop((_name.text.trim(), Validators.parsePrice(_price.text)));
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Editar carril ${widget.lane.number}'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _name,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(labelText: 'Producto'),
              validator: Validators.productName,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _price,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(labelText: 'Precio', prefixText: r'$ '),
              validator: Validators.price,
              onFieldSubmitted: (_) => _save(),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancelar')),
        FilledButton(onPressed: _save, child: const Text('Guardar')),
      ],
    );
  }
}
