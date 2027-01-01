import 'package:dayflow/services/assistant_key_service.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/utils/safe_link.dart';
import 'package:dayflow/widgets/forms/app_text_field.dart';
import 'package:dayflow/widgets/forms/sheet_form.dart';
import 'package:dayflow/widgets/loading_button_label.dart';
import 'package:dayflow/widgets/toast/save_with_toast.dart';
import 'package:material_ui/material_ui.dart';

/// Where Google makes Gemini API keys.
const _geminiKeysUrl = 'https://aistudio.google.com/apikey';

/// Takes a Gemini API key. A saved one never comes back, so the field always
/// starts empty.
class AssistantKeyForm extends StatefulWidget {
  const AssistantKeyForm({super.key, required this.onSaved, this.onCancel});

  final VoidCallback onSaved;

  /// For when a key is already saved. Null shows no Cancel button.
  final VoidCallback? onCancel;

  @override
  State<AssistantKeyForm> createState() => _AssistantKeyFormState();
}

class _AssistantKeyFormState extends State<AssistantKeyForm> {
  final _formKey = GlobalKey<FormState>();
  final _key = TextEditingController();
  bool _isSaving = false;

  @override
  void dispose() {
    _key.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);
    final saved = await saveWithToast(
      context,
      () => updateAssistantKey(_key.text.trim()),
      done: 'API key saved',
      savingText: 'Saving your API key',
    );
    if (!mounted) return;
    setState(() => _isSaving = false);
    if (saved) widget.onSaved();
  }

  @override
  Widget build(BuildContext context) => Form(
    key: _formKey,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpace.md,
      children: [
        AppTextField(
          label: 'Gemini API key',
          hint: 'Paste your key',
          controller: _key,
          obscure: true,
          validator: requiredField('Gemini API key'),
        ),
        Wrap(
          spacing: AppSpace.sm,
          runSpacing: AppSpace.sm,
          children: [
            OutlinedButton(
              onPressed: _isSaving ? null : _save,
              child: LoadingButtonLabel('Save key', isLoading: _isSaving),
            ),
            if (widget.onCancel != null)
              TextButton(
                onPressed: _isSaving ? null : widget.onCancel,
                child: const Text('Cancel'),
              ),
            TextButton(
              onPressed: () => SafeLink.open(_geminiKeysUrl),
              child: const Text('Get a key in Google AI Studio'),
            ),
          ],
        ),
      ],
    ),
  );
}
