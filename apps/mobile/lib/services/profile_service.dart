import 'package:dayflow/models/profile.dart';
import 'package:dayflow/services/api_client.dart';

/// Get the saved name, with the email of the login.
Future<Profile> getProfile() async {
  final row = await api.get('/profile');
  final login = Profile.fromLogin(api.session.value!.user);
  return login.copyWith(name: row['display_name'] as String?);
}

/// Save the name, and keep the picture, which only web can change.
Future<void> updateName(String name) async {
  final saved = await api.get('/profile');
  final body = {'display_name': name, 'avatar_url': saved['avatar_url']};
  await api.put('/profile', body);
}

/// Get the "Page transitions" setting.
Future<bool> getPageTransitions() async {
  final settings = await api.get('/profile/settings');
  return settings['page_transitions'] as bool;
}

/// Save the "Page transitions" setting, and keep the ones only web shows.
Future<void> updatePageTransitions(bool isOn) async {
  final saved = await api.get('/profile/settings');
  await api.put('/profile/settings', {...saved, 'page_transitions': isOn});
}
