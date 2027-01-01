import 'package:dayflow/models/app_portal.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Which side the app opens. Kept on this phone, so a Google sign-in or an
/// email link comes back to the right one.
final portal = PortalStore();

class PortalStore extends ValueNotifier<AppPortal> {
  PortalStore() : super(AppPortal.workspace);

  static const _key = 'portal';

  Future<void> load() async {
    final phone = await SharedPreferences.getInstance();
    value = phone.getString(_key) == AppPortal.client.name
        ? AppPortal.client
        : AppPortal.workspace;
  }

  Future<void> choose(AppPortal next) async {
    value = next;
    final phone = await SharedPreferences.getInstance();
    await phone.setString(_key, next.name);
  }
}
