import 'package:dayflow/features/projects/project_form.dart';
import 'package:dayflow/features/tasks/task_form.dart';
import 'package:dayflow/models/project.dart';
import 'package:dayflow/models/task.dart';
import 'package:dayflow/widgets/forms/form_sheet.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'fake_server.dart';
import 'helpers.dart';

/// A project or client made on the web after the app loaded its lists.
void main() {
  setUpAll(loadFonts);

  final day = DateTime(2026, 12, 9);

  Future<FakeServer> open(
    WidgetTester tester,
    String title,
    Widget form,
  ) async {
    useSize(tester, const Size(390, 1200));
    final server = FakeServer();
    await enterApp(tester, server: server);
    final page = tester.element(find.byType(Scaffold).first);
    showFormSheet(page, title: title, form: form);
    await tester.pumpAndSettle();
    return server;
  }

  testWidgets('a task keeps its project when the app does not know it yet', (
    tester,
  ) async {
    final task = Task(
      id: 'x',
      title: 'Old',
      date: day,
      start: null,
      projectId: 'web-project',
      projectName: 'Made on the web',
    );
    final server = await open(
      tester,
      'Edit task',
      TaskForm(task: task, day: day),
    );
    expect(find.text('Made on the web'), findsOneWidget);
    await fillSheetAndSave(tester, []);
    expect(
      server.requests.lastWhere((r) => r.startsWith('PUT /tasks/x')),
      contains('"project_id":"web-project"'),
    );
  });

  testWidgets('a project keeps its client when the app does not know it yet', (
    tester,
  ) async {
    final project = Project(
      id: 'x',
      name: 'Old',
      clientId: 'web-client',
      clientName: 'Client from the web',
      colorHex: '#000000',
      createdAt: day,
      updatedAt: day,
      isActive: true,
    );
    final server = await open(
      tester,
      'Edit project',
      ProjectForm(project: project),
    );
    expect(find.text('Client from the web'), findsOneWidget);
    await fillSheetAndSave(tester, []);
    expect(
      server.requests.lastWhere((r) => r.startsWith('PUT /projects/x')),
      contains('"project_for":"web-client"'),
    );
  });
}
