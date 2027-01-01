import 'package:dayflow/features/reminders/reminder_form.dart';
import 'package:dayflow/features/tasks/task_form.dart';
import 'package:dayflow/models/reminder.dart';
import 'package:dayflow/models/task.dart';
import 'package:dayflow/utils/date_formatters.dart';
import 'package:dayflow/widgets/forms/form_sheet.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

/// The date fields of a form and the date picker they open.
void main() {
  setUpAll(loadFonts);

  final today = DateUtils.dateOnly(DateTime.now());
  final longAgo = DateTime(today.year - 3, 6, 15);

  Future<void> open(WidgetTester tester, String title, Widget form) async {
    useSize(tester, const Size(390, 1200));
    await enterApp(tester);
    final page = tester.element(find.byType(Scaffold).first);
    showFormSheet(page, title: title, form: form);
    await tester.pumpAndSettle();
  }

  /// Types a day in the open picker, as the pencil in it allows.
  Future<void> typeDay(WidgetTester tester, DateTime day) async {
    await tester.tap(find.byTooltip('Switch to input'));
    await tester.pumpAndSettle();
    final field = find.descendant(
      of: find.byType(DatePickerDialog),
      matching: find.byType(TextFormField),
    );
    await tester.enterText(field, '${day.month}/${day.day}/${day.year}');
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
  }

  Reminder reminder({DateTime? on, DateTime? offUntil}) => Reminder(
    id: 'x',
    title: 'Old',
    description: '',
    time: '9:00 AM',
    days: List.filled(7, on == null),
    remindOn: on,
    isDisabled: offUntil != null,
    disabledUntil: offUntil,
  );

  testWidgets('a task from years ago can move to today', (tester) async {
    final task = Task(id: 'x', title: 'Old', date: longAgo, start: null);
    await open(tester, 'Edit task', TaskForm(task: task, day: longAgo));
    await tester.tap(find.text(DateFormatters.fullDay(longAgo)));
    await tester.pumpAndSettle();
    await typeDay(tester, today);
    expect(find.byType(DatePickerDialog), findsNothing);
    expect(find.text(DateFormatters.fullDay(today)), findsOneWidget);
  });

  testWidgets('a task years ahead can move to today', (tester) async {
    final farAhead = DateTime(today.year + 3, 6, 15);
    final task = Task(id: 'x', title: 'Far', date: farAhead, start: null);
    await open(tester, 'Edit task', TaskForm(task: task, day: farAhead));
    await tester.tap(find.text(DateFormatters.fullDay(farAhead)));
    await tester.pumpAndSettle();
    await typeDay(tester, today);
    expect(find.byType(DatePickerDialog), findsNothing);
    expect(find.text(DateFormatters.fullDay(today)), findsOneWidget);
  });

  testWidgets('a one-time reminder from years ago can get a new date', (
    tester,
  ) async {
    final old = reminder(on: longAgo);
    await open(tester, 'Edit reminder', ReminderForm(reminder: old));
    await tester.tap(find.text(DateFormatters.fullDay(longAgo)));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(find.text(DateFormatters.fullDay(today)), findsOneWidget);
  });

  testWidgets('"Off until" can be cleared and chosen again', (tester) async {
    final paused = reminder(offUntil: today);
    await open(tester, 'Edit reminder', ReminderForm(reminder: paused));
    await tester.tap(find.byTooltip('Clear date'));
    await tester.pumpAndSettle();
    expect(find.text(DateFormatters.fullDay(today)), findsNothing);
    expect(find.byTooltip('Clear date'), findsNothing);

    await tester.tap(find.text('Until you turn it back on'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(find.text(DateFormatters.fullDay(today)), findsOneWidget);
    expect(find.byTooltip('Clear date'), findsOneWidget);
  });

  testWidgets('a one-time reminder keeps its date when the repeat changes', (
    tester,
  ) async {
    final once = reminder(on: today);
    await open(tester, 'Edit reminder', ReminderForm(reminder: once));
    await tester.tap(find.text('Only once, on a date'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Every day').last);
    await tester.pumpAndSettle();
    expect(find.text(DateFormatters.fullDay(today)), findsNothing);
    await tester.tap(find.text('Every day').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Only once, on a date').last);
    await tester.pumpAndSettle();
    expect(find.text(DateFormatters.fullDay(today)), findsOneWidget);
  });
}
