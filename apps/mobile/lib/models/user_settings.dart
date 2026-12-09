import 'package:material_ui/material_ui.dart';

/// The on/off preferences from Settings, like the web's `user_settings`, plus
/// the theme (which the web keeps on the device, not the account).
class UserSettings {
  const UserSettings({
    required this.themeMode,
    this.pageTransitions = true,
    this.inAppReminders = true,
    this.emailUpdates = false,
    this.desktopAlerts = false,
    this.weeklyDigest = true,
  });

  final ThemeMode themeMode;

  /// Fades between tabs when on.
  final bool pageTransitions;
  final bool inAppReminders;
  final bool emailUpdates;
  final bool desktopAlerts;
  final bool weeklyDigest;

  UserSettings copyWith({
    ThemeMode? themeMode,
    bool? pageTransitions,
    bool? inAppReminders,
    bool? emailUpdates,
    bool? desktopAlerts,
    bool? weeklyDigest,
  }) => UserSettings(
    themeMode: themeMode ?? this.themeMode,
    pageTransitions: pageTransitions ?? this.pageTransitions,
    inAppReminders: inAppReminders ?? this.inAppReminders,
    emailUpdates: emailUpdates ?? this.emailUpdates,
    desktopAlerts: desktopAlerts ?? this.desktopAlerts,
    weeklyDigest: weeklyDigest ?? this.weeklyDigest,
  );
}
