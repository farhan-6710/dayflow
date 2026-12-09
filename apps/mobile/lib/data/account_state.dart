import 'package:material_ui/material_ui.dart';

import 'package:dayflow/constants/demo_account.dart';
import 'package:dayflow/models/profile.dart';
import 'package:dayflow/models/user_settings.dart';

/// The signed-in account and its preferences, in memory. Sign in checks
/// [profile]; Settings and Account change it; the app theme follows [settings].
class AccountState {
  AccountState({required ThemeMode themeMode, required DateTime now})
    : profile = ValueNotifier(
        Profile(
          name: DemoAccount.name,
          email: DemoAccount.email,
          password: DemoAccount.password,
          memberSince: DateTime(now.year - 1, 3, 14),
        ),
      ),
      settings = ValueNotifier(UserSettings(themeMode: themeMode));

  final ValueNotifier<Profile> profile;
  final ValueNotifier<UserSettings> settings;

  /// Whether this email and password match the account (email ignores case).
  bool canSignIn(String email, String password) =>
      email.trim().toLowerCase() == profile.value.email.toLowerCase() &&
      password == profile.value.password;

  void dispose() {
    profile.dispose();
    settings.dispose();
  }
}
