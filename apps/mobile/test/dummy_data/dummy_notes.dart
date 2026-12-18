import 'package:dayflow/models/note.dart';

/// Dummy project notes. Bodies are Markdown, as on web.
abstract final class DummyNotes {
  static List<Note> build(DateTime now) => [
    Note(
      id: 'n1',
      projectId: 'p2',
      title: 'Monthly upkeep checklist',
      category: NoteCategory.reference,
      updatedAt: now.subtract(const Duration(days: 2)),
      body:
          '## Every month\n\n'
          '- Update plugins and back up the site\n'
          '- Check the contact form still sends\n'
          '- Refresh the **seasonal menu** banner\n\n'
          'Invoice goes out on the **1st**.',
    ),
    Note(
      id: 'n2',
      projectId: 'p2',
      title: 'Call with Mukta',
      category: NoteCategory.meeting,
      updatedAt: now.subtract(const Duration(days: 6)),
      body:
          'Wants a *gift card* page before the holidays.\n\n'
          '1. Draft the layout\n2. Share a preview link\n3. Go live by the 20th',
    ),
    Note(
      id: 'n3',
      projectId: 'p3',
      title: 'Booking widget options',
      category: NoteCategory.research,
      updatedAt: now.subtract(const Duration(days: 10)),
      body:
          'Compared three booking widgets. The hotel prefers one that '
          'shows **room photos**.\n\n> Keep the page fast on phones.',
    ),
    Note(
      id: 'n4',
      projectId: 'p12',
      title: 'Portfolio ideas',
      updatedAt: now.subtract(const Duration(days: 1)),
      body: 'Show three case studies, each with one *before and after*.',
    ),
  ];
}
