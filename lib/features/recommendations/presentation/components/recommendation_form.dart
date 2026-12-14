import 'package:material_ui/material_ui.dart';

import '../../../../core/shared/widgets/app_button.dart';

class RecommendationForm extends StatefulWidget {
  const RecommendationForm({super.key, required this.isLoading, required this.onSubmit});

  final bool isLoading;
  final ValueChanged<String> onSubmit;

  @override
  State<RecommendationForm> createState() => _RecommendationFormState();
}

class _RecommendationFormState extends State<RecommendationForm> {
  final _question = TextEditingController();

  @override
  void dispose() {
    _question.dispose();
    super.dispose();
  }

  void _submit() => widget.onSubmit(_question.text);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _question,
          maxLength: 200,
          textInputAction: TextInputAction.send,
          onSubmitted: (_) => _submit(),
          decoration: const InputDecoration(
            labelText: 'Antojo o pregunta (opcional)',
            helperText: 'Por ejemplo: algo dulce',
          ),
        ),
        const SizedBox(height: 12),
        AppButton(label: 'Recomendar', isLoading: widget.isLoading, onPressed: _submit),
      ],
    );
  }
}
