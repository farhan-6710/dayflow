import 'package:material_ui/material_ui.dart';

import 'package:dayflow/utils/date_formatters.dart';
import 'package:dayflow/utils/time_text.dart';
import 'package:dayflow/widgets/app_text_field.dart';

/// A read-only field that opens the date picker. [controller] shows the date
/// (its owner sets the first text with `DateFormatters.fullDay`).
class DateField extends StatelessWidget {
  const DateField({
    super.key,
    required this.label,
    required this.date,
    required this.controller,
    required this.onChanged,
  });

  final String label;
  final DateTime date;
  final TextEditingController controller;
  final ValueChanged<DateTime> onChanged;

  Future<void> _pick(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: date,
      firstDate: DateTime(date.year - 1),
      lastDate: DateTime(date.year + 2),
    );
    if (picked == null) return;
    controller.text = DateFormatters.fullDay(picked);
    onChanged(picked);
  }

  @override
  Widget build(BuildContext context) {
    return AppTextField(
      label: label,
      controller: controller,
      readOnly: true,
      onTap: () => _pick(context),
      suffix: const Icon(Icons.calendar_today_outlined),
    );
  }
}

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
