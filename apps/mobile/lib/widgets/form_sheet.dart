import 'package:material_ui/material_ui.dart';

import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/theme/app_text_styles.dart';
import 'package:dayflow/widgets/app_toast.dart';

/// Opens a bottom sheet with a title and a form, and returns what the form
/// saved, or null if the sheet was closed without saving.
Future<T?> showFormSheet<T>(
  BuildContext context, {
  required String title,
  required Widget form,
}) {
  final palette = context.palette;
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    backgroundColor: palette.card,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    // The bottom inset keeps the fields above the keyboard.
    builder: (sheetContext) => Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.viewInsetsOf(sheetContext).bottom,
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSpace.lg,
          0,
          AppSpace.lg,
          AppSpace.xl,
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpace.lg,
            children: [
              Text(
                title,
                style: AppTextStyles.sectionTitle.copyWith(
                  color: palette.foreground,
                ),
              ),
              form,
            ],
          ),
        ),
      ),
    ),
  );
}

/// The fields of a sheet form and its Save button. Save checks every field;
/// if one is wrong it stays open, marks the field and says so in a toast.
/// Otherwise it closes the sheet with the value [onSave] builds.
class SheetForm<T> extends StatefulWidget {
  const SheetForm({super.key, required this.fields, required this.onSave});

  final List<Widget> fields;
  final T Function() onSave;

  @override
  State<SheetForm<T>> createState() => _SheetFormState<T>();
}

class _SheetFormState<T> extends State<SheetForm<T>> {
  final _formKey = GlobalKey<FormState>();

  void _save() {
    if (!_formKey.currentState!.validate()) {
      showAppToast(context, 'Fix the highlighted fields first');
      return;
    }
    Navigator.of(context).pop(widget.onSave());
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        spacing: AppSpace.lg,
        children: [
          ...widget.fields,
          SizedBox(
            width: double.infinity,
            height: AppSizes.tapTarget,
            child: FilledButton(onPressed: _save, child: const Text('Save')),
          ),
        ],
      ),
    );
  }
}

/// A validator for a field that must not be empty.
FormFieldValidator<String> requiredField(String name) =>
    (value) => (value ?? '').trim().isEmpty ? '$name is required' : null;
