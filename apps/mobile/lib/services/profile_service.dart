import 'package:dayflow/models/user_settings.dart';
import 'package:dayflow/services/api_client.dart';

/// The signed-in user's name and preferences (`/profile`).
class ProfileService {
  const ProfileService(this._api);

  final ApiClient _api;

  /// The display name, or null when none is saved.
  Future<String?> fetchName() async =>
      (await _api.row('GET', '/profile'))['display_name'] as String?;

  /// Saves the name and keeps the picture, which only web can change.
  Future<void> saveName(String name) async {
    final saved = await _api.row('GET', '/profile');
    final body = {'display_name': name, 'avatar_url': saved['avatar_url']};
    await _api.row('PUT', '/profile', body: body);
  }

  /// [current] keeps its theme, which belongs to the phone.
  Future<UserSettings> fetchSettings(UserSettings current) async {
    final row = await _api.row('GET', '/profile/settings');
    return current.copyWith(
      pageTransitions: row['page_transitions'] as bool,
      inAppReminders: row['in_app_reminders'] as bool,
      emailUpdates: row['email_updates'] as bool,
      desktopAlerts: row['desktop_alerts'] as bool,
      weeklyDigest: row['weekly_digest'] as bool,
    );
  }

  Future<void> saveSettings(UserSettings settings) => _api.row(
    'PUT',
    '/profile/settings',
    body: {
      'page_transitions': settings.pageTransitions,
      'in_app_reminders': settings.inAppReminders,
      'email_updates': settings.emailUpdates,
      'desktop_alerts': settings.desktopAlerts,
      'weekly_digest': settings.weeklyDigest,
    },
  );
}
