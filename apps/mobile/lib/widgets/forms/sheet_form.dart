import 'package:dayflow/services/api_client.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/widgets/loading_button_label.dart';
import 'package:dayflow/widgets/forms/form_sheet.dart';
import 'package:dayflow/widgets/toast/app_toast.dart';
import 'package:material_ui/material_ui.dart';

/// The fields of a form and its Save button. It closes once the save worked.
/// A toast at the top says what is saving, then how it went. If it fails, the
/// form stays open with everything typed.
class SheetForm extends StatefulWidget {
  const SheetForm({
    super.key,
    required this.fields,
    required this.onSave,
    this.saveLabel = 'Save',
    this.savingText,
  });

  final List<Widget> fields;

  /// Saves, and returns the toast to show.
  final Future<String> Function() onSave;
  final String saveLabel;

  /// The toast's line while saving, for a save that takes longer than usual.
  final String? savingText;

  @override
  State<SheetForm> createState() => _SheetFormState();
}

class _SheetFormState extends State<SheetForm> {
  final _formKey = GlobalKey<FormState>();
  bool _isSaving = false;

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);
    final savingText = FormSheetTitle.savingTextOf(context);
    final usualText = savingText.startsWith('Adding')
        ? 'It shows up in a moment'
        : 'Your changes are on their way';
    final toast = showLoadingToast(
      context,
      savingText,
      description: widget.savingText ?? usualText,
    );
    try {
      toast.done(await widget.onSave());
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      debugPrint('Saving failed: $e');
      // The form stays open with everything typed
      toast.failed(errorMessage(e));
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_isSaving,
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 14,
          children: [
            ...widget.fields,
            FilledButton(
              onPressed: _isSaving ? null : _save,
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(AppSizes.tapTarget),
              ),
              child: LoadingButtonLabel(widget.saveLabel, isLoading: _isSaving),
            ),
          ],
        ),
      ),
    );
  }
}

/// A validator for a field that must not be empty.
FormFieldValidator<String> requiredField(String name) =>
    (value) => (value ?? '').trim().isEmpty ? '$name is required' : null;
