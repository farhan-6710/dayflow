import 'package:dayflow/features/client_activities/activity_meeting_form.dart';
import 'package:dayflow/features/client_activities/activity_task_form.dart';
import 'package:dayflow/features/client_activities/meeting_end_rules.dart';
import 'package:dayflow/features/dashboard/todo_form.dart';
import 'package:dayflow/features/projects/link_form.dart';
import 'package:dayflow/features/projects/project_form.dart';
import 'package:dayflow/features/reminders/reminder_form.dart';
import 'package:dayflow/features/tasks/task_form.dart';
import 'package:dayflow/models/activity_options.dart';
import 'package:dayflow/models/client_activity.dart';
import 'package:dayflow/models/project.dart';
import 'package:dayflow/models/reference_link.dart';
import 'package:dayflow/models/reminder.dart';
import 'package:dayflow/models/task.dart';
import 'package:dayflow/models/todo.dart';
import 'package:dayflow/widgets/forms/form_sheet.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'fake_server.dart';
import 'helpers.dart';

/// What the toast says while each form saves: what it saves, then a line.
void main() {
  setUpAll(loadFonts);

  const adding = 'It shows up in a moment';
  const saving = 'Your changes are on their way';
  final day = DateTime(2026, 12, 9);
  Future<void> onSaved() async {}

  ActivityMeeting meeting(MeetingVenue venue) => ActivityMeeting(
    id: 'x',
    projectId: 'p1',
    title: 'Old',
    description: '',
    status: ActivityStatus.pending,
    date: day,
    time: '10:00 AM',
    endDate: day,
    endTime: '11:00 AM',
    venue: venue,
  );

  final forms = <(String, Widget, String, String)>[
    ('New task', TaskForm(day: day), 'Adding task', adding),
    (
      'Edit task',
      TaskForm(
        task: Task(id: 'x', title: 'Old', date: day, start: null),
        day: day,
      ),
      'Saving task',
      saving,
    ),
    ('New project', const ProjectForm(), 'Adding project', adding),
    (
      'Edit project',
      ProjectForm(
        project: Project(
          id: 'x',
          name: 'Old',
          clientId: null,
          clientName: 'Myself',
          colorHex: '#000000',
          createdAt: day,
          updatedAt: day,
          isActive: true,
        ),
      ),
      'Saving project',
      saving,
    ),
    (
      'New link',
      LinkForm(projectId: 'p1', onSaved: onSaved),
      'Adding link',
      adding,
    ),
    (
      'Edit link',
      LinkForm(
        projectId: 'p1',
        link: const ReferenceLink(id: 'x', projectId: 'p1', url: 'https://a.b'),
        onSaved: onSaved,
      ),
      'Saving link',
      saving,
    ),
    ('New todo', const TodoForm(), 'Adding todo', adding),
    (
      'Edit todo',
      const TodoForm(
        todo: Todo(id: 'x', title: 'Old', details: ''),
      ),
      'Saving todo',
      saving,
    ),
    ('New reminder', const ReminderForm(), 'Adding reminder', adding),
    (
      'Edit reminder',
      ReminderForm(
        reminder: Reminder(
          id: 'x',
          title: 'Old',
          description: '',
          time: '9:00 AM',
          days: List.filled(7, true),
        ),
      ),
      'Saving reminder',
      saving,
    ),
    (
      'New task',
      ActivityTaskForm(projectId: 'p1', onSaved: onSaved),
      'Adding task',
      adding,
    ),
    (
      'Edit task',
      ActivityTaskForm(
        projectId: 'p1',
        task: ActivityTask(
          id: 'x',
          projectId: 'p1',
          title: 'Old',
          description: '',
          status: ActivityStatus.pending,
          date: day,
          time: '10:00 AM',
          priority: ActivityPriority.medium,
        ),
        onSaved: onSaved,
      ),
      'Saving task',
      saving,
    ),
    (
      'New meeting',
      ActivityMeetingForm(projectId: 'p1', onSaved: onSaved),
      'Adding meeting',
      meetLinkWait,
    ),
    (
      'Edit meeting',
      ActivityMeetingForm(
        projectId: 'p1',
        meeting: meeting(MeetingVenue.online),
        onSaved: onSaved,
      ),
      'Saving meeting',
      meetLinkWait,
    ),
    (
      'Edit meeting',
      ActivityMeetingForm(
        projectId: 'p1',
        meeting: meeting(
          MeetingVenue.values.firstWhere((v) => v != MeetingVenue.online),
        ),
        onSaved: onSaved,
      ),
      'Saving meeting',
      saving,
    ),
  ];

  for (final (title, form, what, line) in forms) {
    testWidgets('${form.runtimeType} "$title" says "$what", "$line"', (
      tester,
    ) async {
      useSize(tester, const Size(390, 1200));
      final server = FakeServer();
      await enterApp(tester, server: server);
      final page = tester.element(find.byType(Scaffold).first);
      showFormSheet(page, title: title, form: form);
      await tester.pumpAndSettle();
      final sheet = find.byType(BottomSheet);
      expect(
        find.descendant(of: sheet, matching: find.text(title)),
        findsOneWidget,
      );
      await tester.enterText(
        find.descendant(of: sheet, matching: find.byType(TextFormField)).first,
        form is LinkForm ? 'https://a.b' : 'Name',
      );
      server.delay = const Duration(seconds: 1);
      await tester.ensureVisible(find.text('Save'));
      await tester.tap(find.text('Save'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text(what), findsOneWidget);
      expect(find.text(line), findsOneWidget);
      await tester.pumpAndSettle();
    });
  }
}
