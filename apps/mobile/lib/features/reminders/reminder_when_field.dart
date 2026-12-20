import 'package:material_ui/material_ui.dart';

import 'package:dayflow/features/reminders/repeat_days_field.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/utils/date_formatters.dart';
import 'package:dayflow/widgets/picker_fields.dart';
import 'package:dayflow/widgets/sheet_form.dart';
import 'package:dayflow/widgets/tab_reveal.dart';
import 'package:dayflow/theme/app_motion.dart';
import 'package:dayflow/features/reminders/reminder_repeat.dart';
import 'package:dayflow/widgets/app_dropdown_field.dart';

/// "Repeat", like in a calendar app, and under it what the choice needs: the
/// days, or a date. Switching keeps what was chosen in both.
class ReminderWhenField extends StatefulWidget {
  const ReminderWhenField({
    super.key,
    required this.repeat,
    required this.date,
    required this.days,
    required this.onRepeat,
    required this.onDate,
    required this.onDays,
  });

  final ReminderRepeat repeat;
  final DateTime? date;

  /// Which days repeat, Monday first.
  final List<bool> days;
  final ValueChanged<ReminderRepeat> onRepeat;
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
    spacing: AppSpace.sm,
    children: [
      AppDropdownField<ReminderRepeat>(
        label: 'Repeat',
        value: widget.repeat,
        options: [for (final r in ReminderRepeat.values) (r, r.label)],
        onChanged: widget.onRepeat,
      ),
      // Only two choices need more, and it grows into place
      AnimatedSize(
        duration: AppMotion.revealOf(context),
        curve: AppMotion.slideCurve,
        child: TabReveal(
          tab: widget.repeat,
          child: switch (widget.repeat) {
            ReminderRepeat.once => DateField(
              label: 'Date',
              date: widget.date,
              controller: _dateText,
              firstDate: DateFormatters.dayOf(DateTime.now()),
              validator: requiredField('Date'),
              onChanged: widget.onDate,
            ),
            ReminderRepeat.custom => RepeatDaysField(
              label: 'On these days',
              days: widget.days,
              onChanged: widget.onDays,
            ),
            _ => const SizedBox(width: double.infinity),
          },
        ),
      ),
    ],
  );
}
