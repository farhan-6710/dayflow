import 'package:material_ui/material_ui.dart';

import 'package:dayflow/models/auth_account.dart';
import 'package:dayflow/models/profile.dart';
import 'package:dayflow/models/user_settings.dart';
import 'package:dayflow/services/profile_service.dart';

/// The signed-in account and its preferences. The theme follows [settings]
/// and stays on the phone; the rest is saved to the account.
class AccountState {
  AccountState(this._service, {required ThemeMode themeMode})
    : settings = ValueNotifier(UserSettings(themeMode: themeMode));

  final ProfileService _service;

  final profile = ValueNotifier(
    Profile(name: '', email: '', memberSince: DateTime.now()),
  );
  final ValueNotifier<UserSettings> settings;

  /// After sign-in: the name and email of the login, until [load] is done.
  void showAccount(AuthAccount account) => profile.value = Profile(
    name: account.name,
    email: account.email,
    memberSince: account.memberSince,
  );

  /// The same login with a new email, once its links were opened.
  void showEmail(String email) =>
      profile.value = profile.value.copyWith(email: email);

  /// Fetches the saved name and preferences. A failure keeps what shows.
  Future<void> load() async {
    final email = profile.value.email;
    try {
      final name = await _service.fetchName();
      final saved = await _service.fetchSettings(settings.value);
      if (profile.value.email != email) return; // Someone else signed in.
      if (name != null) profile.value = profile.value.copyWith(name: name);
      settings.value = saved.copyWith(themeMode: settings.value.themeMode);
    } catch (e) {
      debugPrint('Loading the account failed: $e');
    }
  }

  /// Throws if the save fails, so the screen can say so.
  Future<void> saveName(String name) async {
    await _service.saveName(name);
    profile.value = profile.value.copyWith(name: name);
  }

  /// Shows the change at once, and takes it back and throws if it can't be
  /// saved.
  Future<void> saveSettings(UserSettings next) async {
    final before = settings.value;
    settings.value = next;
    try {
      await _service.saveSettings(next);
    } catch (_) {
      settings.value = before;
      rethrow;
    }
  }

  void dispose() {
    profile.dispose();
    settings.dispose();
  }
}
