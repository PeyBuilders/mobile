import 'package:material_ui/material_ui.dart';

import '../viewmodels/polling_view_model.dart';
import 'app_form_field.dart';

/// Formulario en diálogo. Se cierra solo si [onSubmit] tiene éxito; si no,
/// muestra los errores del servidor sin perder lo escrito.
class AppFormDialog extends StatefulWidget {
  const AppFormDialog({
    super.key,
    required this.title,
    required this.fields,
    required this.viewModel,
    required this.onSubmit,
    this.submitLabel = 'Guardar',
  });

  static Future<bool> show(
    BuildContext context, {
    required String title,
    required List<AppFormField> fields,
    required PollingViewModel<Object?> viewModel,
    required Future<bool> Function(Map<String, String> values) onSubmit,
    String submitLabel = 'Guardar',
  }) async {
    viewModel.clearSubmitError();
    final saved = await showDialog<bool>(
      context: context,
      builder: (_) => AppFormDialog(
        title: title,
        fields: fields,
        viewModel: viewModel,
        onSubmit: onSubmit,
        submitLabel: submitLabel,
      ),
    );
    return saved ?? false;
  }

  final String title;
  final List<AppFormField> fields;
  final PollingViewModel<Object?> viewModel;
  final Future<bool> Function(Map<String, String> values) onSubmit;
  final String submitLabel;

  @override
  State<AppFormDialog> createState() => _AppFormDialogState();
}

class _AppFormDialogState extends State<AppFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final Map<String, TextEditingController> _controllers = {
    for (final field in widget.fields) field.name: TextEditingController(text: field.initial),
  };

  Map<String, String> get _values => {
    for (final entry in _controllers.entries) entry.key: entry.value.text.trim(),
  };

  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final ok = await widget.onSubmit(_values);
    if (ok && mounted) Navigator.of(context).pop(true);
  }

  Widget _field(AppFormField field) {
    final controller = _controllers[field.name]!;
    // El error del servidor va en la decoración: no debe impedir reenviar.
    final decoration = InputDecoration(
      labelText: field.label,
      helperText: field.helper,
      errorText: widget.viewModel.fieldErrors[field.name],
    );
    String? validate(String? value) => field.validator?.call(value, _values);
    final options = field.options;
    if (options != null) {
      return DropdownButtonFormField<String>(
        initialValue: options.containsKey(field.initial) ? field.initial : null,
        isExpanded: true,
        decoration: decoration,
        items: [
          for (final option in options.entries)
            DropdownMenuItem(value: option.key, child: Text(option.value)),
        ],
        validator: validate,
        onChanged: (value) => controller.text = value ?? '',
      );
    }
    return TextFormField(
      controller: controller,
      decoration: decoration,
      keyboardType: field.keyboardType,
      maxLength: field.maxLength,
      validator: validate,
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.viewModel,
      builder: (context, _) {
        final vm = widget.viewModel;
        return AlertDialog(
          title: Text(widget.title),
          scrollable: true,
          content: SizedBox(
            width: 400,
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final field in widget.fields) ...[_field(field), const SizedBox(height: 12)],
                  if (vm.submitError != null)
                    Semantics(
                      liveRegion: true,
                      child: Text(
                        vm.submitError!,
                        style: TextStyle(color: Theme.of(context).colorScheme.error),
                      ),
                    ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: vm.canSubmit ? _submit : null,
              child: Text(vm.isBusy ? 'Guardando…' : widget.submitLabel),
            ),
          ],
        );
      },
    );
  }
}
