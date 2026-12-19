import 'package:dayflow/models/todo.dart';

/// Dummy dashboard todos.
abstract final class DummyTodos {
  static const all = [
    Todo(
      id: 'd1',
      title: 'Send invoice to Eat Rite',
      details: 'October site upkeep',
    ),
    Todo(
      id: 'd2',
      title: 'Review Saptagiri homepage',
      details: 'Check the new menu section',
    ),
    Todo(
      id: 'd3',
      title: 'Renew Mantoor domain',
      details: 'Expires next week',
      isDone: true,
    ),
    Todo(
      id: 'd4',
      title: 'Collect Brightside logo files',
      details: 'Ask for the SVG versions',
    ),
  ];
}
