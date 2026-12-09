/// The note route's argument: [noteId] null opens a new, unsaved note.
typedef NoteRouteArgs = ({String projectId, String? noteId});

/// Names of the screens opened on top of the app shell, like the web's route
/// constants. `app/app_router.dart` builds the screen for each name, so
/// features open each other's screens without importing them.
abstract final class AppRoutes {
  /// Argument: the project id.
  static const project = '/project';

  /// Argument: `NoteRouteArgs`.
  static const note = '/project/note';

  /// Argument: the client id.
  static const client = '/client';
  static const notifications = '/notifications';
  static const analytics = '/analytics';
  static const account = '/account';
  static const settings = '/settings';

  /// Client portal. Argument: the project id.
  static const portalProject = '/portal/project';
}
