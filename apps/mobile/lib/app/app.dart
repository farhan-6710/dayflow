import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'package:dayflow/app/app_destination.dart';
import 'package:dayflow/app/app_router.dart';
import 'package:dayflow/app/app_shell.dart';
import 'package:dayflow/app/client_portal_shell.dart';
import 'package:dayflow/app/portal_destination.dart';
import 'package:dayflow/app/system_bars.dart';
import 'package:dayflow/constants/brand_manifest.dart';
import 'package:dayflow/data/app_data.dart';
import 'package:dayflow/features/auth/sign_in_screen.dart';
import 'package:dayflow/models/portal.dart';
import 'package:dayflow/services/app_services.dart';
import 'package:dayflow/services/auth_service.dart';
import 'package:dayflow/theme/app_theme.dart';

/// The root widget. It owns [AppData], follows the Supabase session (none
/// shows Sign in), and keeps which portal shows and each portal's tab.
class DayFlowApp extends StatefulWidget {
  const DayFlowApp({super.key, this.services});

  /// Fakes in tests; the real Supabase services otherwise.
  final AppServices? services;

  @override
  State<DayFlowApp> createState() => _DayFlowAppState();
}

class _DayFlowAppState extends State<DayFlowApp> {
  late final _data = AppData(services: widget.services);

  // Pages opened on top (Account's quick links) switch tabs through this.
  final _workspaceTab = ValueNotifier(AppDestination.home);
  final _portalTab = ValueNotifier(PortalDestination.home);

  /// Null shows the sign-in screen.
  Portal? _portal;
  late final StreamSubscription<AuthAccount?> _session;
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _session = _data.auth.changes.listen(_onSession);
    // Back in front: fetch again, which also picks up changes made on web.
    _lifecycle = AppLifecycleListener(
      onResume: () => _portal == null ? null : _data.loadAll(),
    );
  }

  @override
  void dispose() {
    _session.cancel();
    _lifecycle.dispose();
    _data.dispose();
    _workspaceTab.dispose();
    _portalTab.dispose();
    super.dispose();
  }

  /// Signed in (or a saved session on start): open the workspace and load.
  /// Signed out: back to Sign in, with the data and alerts cleared.
  void _onSession(AuthAccount? account) {
    if (account == null) {
      _data.clearAll();
      _openPortal(null);
    } else if (_portal == null) {
      _data.account.showAccount(account);
      _data.loadAll();
      _openPortal(Portal.workspace);
    }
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
          builder: (context, child) =>
              SystemBars(child: child ?? const SizedBox.shrink()),
          home: switch (_portal) {
            null => const SignInScreen(),
            Portal.workspace => AppShell(
              tab: _workspaceTab,
              onOpenPortal: _openPortal,
            ),
            Portal.client => ClientPortalShell(
              tab: _portalTab,
              onOpenPortal: _openPortal,
            ),
          },
        ),
      ),
    );
  }
}
