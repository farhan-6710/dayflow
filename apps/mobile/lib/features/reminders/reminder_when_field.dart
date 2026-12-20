import 'package:material_ui/material_ui.dart';

import 'package:dayflow/features/reminders/repeat_days_field.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/utils/date_formatters.dart';
import 'package:dayflow/widgets/picker_fields.dart';
import 'package:dayflow/widgets/pill_switch.dart';
import 'package:dayflow/widgets/sheet_form.dart';
import 'package:dayflow/widgets/tab_reveal.dart';

/// "Repeats" or "One time", and under it what that needs: the weekdays, or a
/// date. Switching keeps what was chosen in both.
class ReminderWhenField extends StatefulWidget {
  const ReminderWhenField({
    super.key,
    required this.isOnce,
    required this.date,
    required this.days,
    required this.onKind,
    required this.onDate,
    required this.onDays,
  });

  final bool isOnce;
  final DateTime? date;

  /// Which days repeat, Monday first.
  final List<bool> days;
  final ValueChanged<bool> onKind;
  final ValueChanged<DateTime> onDate;
  final ValueChanged<List<bool>> onDays;

  @override
  State<ReminderWhenField> createState() => _ReminderWhenFieldState();
}

class _ReminderWhenFieldState extends State<ReminderWhenField> {
  late final _dateText = TextEditingController(
    text: widget.date == null ? '' : DateFormatters.fullDay(widget.date!),
  );

  @override
  void dispose() {
    _dateText.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: AppSpace.md,
    children: [
      PillSwitch(
        options: const [(false, 'Repeats'), (true, 'One time')],
        selected: widget.isOnce,
        onSelect: widget.onKind,
      ),
      TabReveal(
        tab: widget.isOnce,
        child: widget.isOnce
            ? DateField(
                label: 'Date',
                date: widget.date,
                controller: _dateText,
                firstDate: DateFormatters.dayOf(DateTime.now()),
                validator: requiredField('Date'),
                onChanged: widget.onDate,
              )
            : RepeatDaysField(days: widget.days, onChanged: widget.onDays),
      ),
    ],
  );
}
