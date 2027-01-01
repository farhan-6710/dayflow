import 'dart:math';

import 'package:dayflow/utils/date_formatters.dart';
import 'package:dayflow/widgets/forms/app_text_field.dart';
import 'package:material_ui/material_ui.dart';

/// A read-only field that shows [date] and opens the date picker.
class DateField extends StatefulWidget {
  const DateField({
    super.key,
    required this.label,
    required this.date,
    required this.onChanged,
    this.onClear,
    this.hint = 'Choose a date',
    this.firstDate,
    this.validator,
  });

  final String label;

  /// Null when no date is chosen yet.
  final DateTime? date;
  final ValueChanged<DateTime> onChanged;

  /// For a date that can be left out: a button takes it away.
  final VoidCallback? onClear;
  final String hint;

  /// The first day that can be chosen. Without it, a year before the
  /// date or today.
  final DateTime? firstDate;
  final FormFieldValidator<String>? validator;

  @override
  State<DateField> createState() => _DateFieldState();
}

class _DateFieldState extends State<DateField> {
  late final _text = TextEditingController(
    text: widget.date == null ? '' : DateFormatters.fullDay(widget.date!),
  );

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _pick() async {
    final today = DateTime.now();
    final start = widget.date ?? today;
    // A date years away can still move to today
    final first = widget.firstDate ?? DateTime(min(start.year, today.year) - 1);
    final picked = await showDatePicker(
      context: context,
      // A date already past can't start the picker.
      initialDate: start.isBefore(first) ? first : start,
      firstDate: first,
      lastDate: DateTime(max(start.year, today.year) + 2),
    );
    if (picked == null || !mounted) return;
    _text.text = DateFormatters.fullDay(picked);
    widget.onChanged(picked);
  }

  void _clear() {
    _text.clear();
    widget.onClear!();
  }

  @override
  Widget build(BuildContext context) {
    final canClear = widget.onClear != null && widget.date != null;
    return AppTextField(
      label: widget.label,
      controller: _text,
      validator: widget.validator,
      hint: widget.hint,
      readOnly: true,
      onTap: _pick,
      suffix: canClear
          ? IconButton(
              tooltip: 'Clear date',
              onPressed: _clear,
              icon: const Icon(Icons.close_rounded),
            )
          : const Icon(Icons.calendar_today_outlined),
    );
  }
}
