import 'package:dayflow/utils/time_text.dart';
import 'package:dayflow/widgets/forms/app_text_field.dart';
import 'package:material_ui/material_ui.dart';

/// A read-only field that opens the time picker and writes "7:00 AM".
class TimeField extends StatelessWidget {
  const TimeField({
    super.key,
    required this.label,
    required this.controller,
    this.validator,
  });

  final String label;
  final TextEditingController controller;
  final FormFieldValidator<String>? validator;

  Future<void> _pick(BuildContext context) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeText.parse(controller.text) ?? TimeOfDay.now(),
    );
    if (picked != null) controller.text = TimeText.format(picked);
  }

  @override
  Widget build(BuildContext context) {
    return AppTextField(
      label: label,
      controller: controller,
      validator: validator,
      readOnly: true,
      onTap: () => _pick(context),
      suffix: const Icon(Icons.schedule_rounded),
    );
  }
}
