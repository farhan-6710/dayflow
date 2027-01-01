import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The themes to choose from in Settings.
enum ThemeChoice {
  system('System', Icons.phone_android_rounded, ThemeMode.system),
  light('Light', Icons.light_mode_outlined, ThemeMode.light),
  dark('Dark', Icons.dark_mode_outlined, ThemeMode.dark);

  const ThemeChoice(this.label, this.icon, this.mode);

  final String label;
  final IconData icon;
  final ThemeMode mode;
}

/// The theme the app shows. The choice is kept on this phone, so the app opens
/// with it again after it was closed.
final theme = ThemeStore();

class ThemeStore extends ValueNotifier<ThemeChoice> {
  ThemeStore() : super(ThemeChoice.system);

  static const _key = 'theme';
  static const _phone = MethodChannel('dayflow/theme');

  /// A choice that no longer exists, such as the old Auto, follows the phone.
  Future<void> load() async {
    final phone = await SharedPreferences.getInstance();
    final saved = ThemeChoice.values.asNameMap()[phone.getString(_key)];
    _show(saved ?? ThemeChoice.system);
  }

  Future<void> choose(ThemeChoice next) async {
    _show(next);
    final phone = await SharedPreferences.getInstance();
    await phone.setString(_key, next.name);
  }

  void _show(ThemeChoice next) {
    value = next;
    _tellPhone();
  }

  /// Tells Android which theme the app shows (`MainActivity.kt`), so its
  /// window before the first frame is not light while the app is dark. Other
  /// phones and tests have no such channel, which is fine.
  Future<void> _tellPhone() async {
    try {
      await _phone.invokeMethod<void>('setNightMode', value.mode.name);
    } on MissingPluginException {
      return;
    } on PlatformException catch (e) {
      debugPrint('Telling the phone the theme failed: $e');
    }
  }
}
