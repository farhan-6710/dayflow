import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'package:dayflow/app/app_destination.dart';
import 'package:dayflow/app/app_home.dart';
import 'package:dayflow/app/app_router.dart';
import 'package:dayflow/app/portal_destination.dart';
import 'package:dayflow/app/system_bars.dart';
import 'package:dayflow/constants/brand_manifest.dart';
import 'package:dayflow/data/app_data.dart';
import 'package:dayflow/models/auth_account.dart';
import 'package:dayflow/models/portal.dart';
import 'package:dayflow/services/app_services.dart';
import 'package:dayflow/theme/app_theme.dart';

/// The root widget: owns [AppData], follows the sign-in, keeps the open portal.
class DayFlowApp extends StatefulWidget {
  const DayFlowApp({super.key, this.services});

  /// Fakes in tests; the real services otherwise.
  final AppServices? services;

  @override
  State<DayFlowApp> createState() => _DayFlowAppState();
}

class _DayFlowAppState extends State<DayFlowApp> {
  late final _data = AppData(services: widget.services);

  final _workspaceTab = ValueNotifier(AppDestination.home);
  final _portalTab = ValueNotifier(PortalDestination.home);

  /// Whose data is loaded, or null.
  String? _accountId;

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
      onResume: () {
        if (_portal != null) _data.loadAll();
        if (_portal == Portal.client) _data.portal.load();
      },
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

  /// Signed in, now or before: open the workspace and load. Signed out: clear
  /// everything. A renewed login of the same person can only bring a new email.
  void _onSession(AuthAccount? account) {
    if (account != null && account.id == _accountId) {
      return _data.account.showEmail(account.email);
    }
    _accountId = account?.id;
    _data.clearAll();
    if (account == null) return _openPortal(null);
    _data.account.showAccount(account);
    _data.loadAll();
    _openPortal(Portal.workspace);
  }

  /// Shows a portal, or the sign-in screen for null. A portal opens on Home.
  void _openPortal(Portal? portal) {
    if (portal == Portal.client) _data.portal.load();
    setState(() {
      _portal = portal;
      _workspaceTab.value = AppDestination.home;
      _portalTab.value = PortalDestination.home;
    });
  }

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
          home: AppHome(
            portal: _portal,
            workspaceTab: _workspaceTab,
            portalTab: _portalTab,
            onOpenPortal: _openPortal,
          ),
        ),
      ),
    );
  }
}
