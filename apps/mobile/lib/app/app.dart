import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import 'package:dayflow/app/app_destination.dart';
import 'package:dayflow/app/app_router.dart';
import 'package:dayflow/app/app_shell.dart';
import 'package:dayflow/app/client_portal_shell.dart';
import 'package:dayflow/app/portal_destination.dart';
import 'package:dayflow/constants/brand_manifest.dart';
import 'package:dayflow/data/app_data.dart';
import 'package:dayflow/features/auth/sign_in_screen.dart';
import 'package:dayflow/models/portal.dart';
import 'package:dayflow/theme/app_theme.dart';

/// The root widget. It owns the in-memory [AppData], which portal is showing
/// (none means the sign-in screen), and each portal's selected tab.
class DayFlowApp extends StatefulWidget {
  const DayFlowApp({super.key});

  @override
  State<DayFlowApp> createState() => _DayFlowAppState();
}

class _DayFlowAppState extends State<DayFlowApp> {
  // Filled from the dummy data; the theme starts from the device.
  final _data = AppData(
    themeMode: PlatformDispatcher.instance.platformBrightness == Brightness.dark
        ? ThemeMode.dark
        : ThemeMode.light,
  );

  // Pages opened on top (Account's quick links) switch tabs through this.
  final _workspaceTab = ValueNotifier(AppDestination.home);
  final _portalTab = ValueNotifier(PortalDestination.home);

  /// Null shows the sign-in screen. There is no real auth in this milestone.
  Portal? _portal;

  @override
  void dispose() {
    _data.dispose();
    _workspaceTab.dispose();
    _portalTab.dispose();
    super.dispose();
  }

  /// Shows a portal, or the sign-in screen for null. A portal opens on Home.
  void _openPortal(Portal? portal) => setState(() {
    _portal = portal;
    _workspaceTab.value = AppDestination.home;
    _portalTab.value = PortalDestination.home;
  });

  @override
  Widget build(BuildContext context) {
    final router = AppRouter(
      portal: _portal ?? Portal.workspace,
      workspaceTab: _workspaceTab,
      portalTab: _portalTab,
    );
    // Above MaterialApp, so sheets, dialogs and pushed pages reach the data.
    return AppDataScope(
      data: _data,
      child: ValueListenableBuilder(
        valueListenable: _data.account.settings,
        builder: (context, settings, _) => MaterialApp(
          title: BrandManifest.name,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: settings.themeMode,
          onGenerateRoute: router.build,
          home: switch (_portal) {
            null => SignInScreen(
              onContinue: () => _openPortal(Portal.workspace),
            ),
            Portal.workspace => AppShell(
              tab: _workspaceTab,
              onSignOut: () => _openPortal(null),
              onOpenPortal: _openPortal,
            ),
            Portal.client => ClientPortalShell(
              tab: _portalTab,
              onSignOut: () => _openPortal(null),
              onOpenPortal: _openPortal,
            ),
          },
        ),
      ),
    );
  }
}
