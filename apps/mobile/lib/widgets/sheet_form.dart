import 'package:material_ui/material_ui.dart';

import 'package:dayflow/services/api_client.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/theme/app_text_styles.dart';
import 'package:dayflow/widgets/app_toast.dart';
import 'package:dayflow/widgets/busy_label.dart';

/// The fields of a form and its Save button. It closes once the save worked.
/// If it fails, the form stays open with everything typed, and says why.
class SheetForm extends StatefulWidget {
  const SheetForm({
    super.key,
    required this.fields,
    required this.onSave,
    this.saveLabel = 'Save',
  });

  final List<Widget> fields;

  /// Saves, and returns the toast to show.
  final Future<String> Function() onSave;
  final String saveLabel;

  @override
  State<SheetForm> createState() => _SheetFormState();
}

class _SheetFormState extends State<SheetForm> {
  final _formKey = GlobalKey<FormState>();
  bool _isSaving = false;
  String? _error;

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _isSaving = true;
      _error = null;
    });
    try {
      final done = await widget.onSave();
      if (!mounted) return;
      showAppToast(context, done);
      Navigator.of(context).pop();
    } catch (e) {
      debugPrint('Saving failed: $e');
      if (!mounted) return;
      setState(() {
        _isSaving = false;
        _error = errorMessage(e);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final error = _error;
    return PopScope(
      canPop: !_isSaving,
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 14,
          children: [
            ...widget.fields,
            // Not a toast: the sheet would cover it
            if (error != null)
              Semantics(
                liveRegion: true,
                child: Text(
                  error,
                  style: AppTextStyles.label.copyWith(
                    color: context.palette.destructive,
                  ),
                ),
              ),
            FilledButton(
              onPressed: _isSaving ? null : _save,
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(AppSizes.tapTarget),
              ),
              child: BusyLabel(widget.saveLabel, isBusy: _isSaving),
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
