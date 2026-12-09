import 'package:material_ui/material_ui.dart';

import 'package:dayflow/constants/demo_account.dart';
import 'package:dayflow/models/profile.dart';
import 'package:dayflow/models/user_settings.dart';
import 'package:dayflow/services/auth_service.dart';

/// The signed-in account and its preferences, in memory. Sign-in fills the
/// name and email; Settings and Account change it; the theme follows [settings].
class AccountState {
  AccountState({required ThemeMode themeMode, required DateTime now})
    : profile = ValueNotifier(
        Profile(
          name: DemoAccount.name,
          email: DemoAccount.email,
          memberSince: DateTime(now.year - 1, 3, 14),
        ),
      ),
      settings = ValueNotifier(UserSettings(themeMode: themeMode));

  final ValueNotifier<Profile> profile;
  final ValueNotifier<UserSettings> settings;

  /// After sign-in: show the signed-in name and email.
  void showAccount(AuthAccount account) => profile.value = profile.value
      .copyWith(name: account.name, email: account.email);

  void dispose() {
    profile.dispose();
    settings.dispose();
  }
}
