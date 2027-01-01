import 'package:dayflow/app/opening_animation.dart';
import 'package:dayflow/app/system_bars.dart';
import 'package:dayflow/app/workspace_layout.dart';
import 'package:dayflow/constants/brand_manifest.dart';
import 'package:dayflow/data/app_data.dart';
import 'package:dayflow/data/app_data_scope.dart';
import 'package:dayflow/data/portal_store.dart';
import 'package:dayflow/data/theme_store.dart';
import 'package:dayflow/features/auth/sign_in_screen.dart';
import 'package:dayflow/features/portal/portal_access_check.dart';
import 'package:dayflow/models/app_portal.dart';
import 'package:dayflow/services/api_client.dart';
import 'package:dayflow/services/auth_service.dart';
import 'package:dayflow/theme/app_theme.dart';
import 'package:dayflow/widgets/toast/app_toast.dart';
import 'package:material_ui/material_ui.dart';

/// The root widget: shows Sign in, the workspace or the client portal, and loads
/// or clears [data] when someone signs in or out.
class DayFlowApp extends StatefulWidget {
  const DayFlowApp({super.key, required this.data});

  final AppData data;

  @override
  State<DayFlowApp> createState() => _DayFlowAppState();
}

class _DayFlowAppState extends State<DayFlowApp> {
  final _navigator = GlobalKey<NavigatorState>();

  /// Who is signed in. Null shows the sign-in screen.
  String? _userId = api.session.value?.userId;
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    if (_userId == null) {
      widget.data.clear();
    } else {
      widget.data.start();
    }
    api.session.addListener(_onSession);
    authLinkMessage.addListener(_showLinkMessage);
    portal.addListener(_closePages);
    // The app may have been opened by the link itself
    WidgetsBinding.instance.addPostFrameCallback((_) => _showLinkMessage());
    // Back in front: load again, which also picks up changes made on web
    _lifecycle = AppLifecycleListener(
      onResume: () {
        if (_userId != null) widget.data.loadAll();
      },
    );
  }

  @override
  void dispose() {
    api.session.removeListener(_onSession);
    authLinkMessage.removeListener(_showLinkMessage);
    portal.removeListener(_closePages);
    _lifecycle.dispose();
    widget.data.dispose();
    super.dispose();
  }

  void _onSession() {
    final session = api.session.value;
    // The same person with a renewed login. Only the email can be new
    if (session != null && session.userId == _userId) {
      widget.data.showLogin(session);
      return;
    }
    setState(() => _userId = session?.userId);
    widget.data.clear();
    _closePages();
    if (session != null) widget.data.start();
  }

  /// Someone else, nobody, or the other side of the app: nothing stays on top.
  void _closePages() =>
      _navigator.currentState?.popUntil((route) => route.isFirst);

  /// Says how a Google sign-in or email link went.
  void _showLinkMessage() {
    final message = authLinkMessage.value;
    final context = _navigator.currentContext;
    if (message == null || context == null) return;
    showAppToast(context, message);
    authLinkMessage.value = null;
  }

  Widget _home() {
    if (_userId == null) return const SignInScreen();
    if (portal.value == AppPortal.workspace) return const WorkspaceLayout();
    // A new key starts again when another person signs in
    return PortalAccessCheck(key: ValueKey(_userId));
  }

  @override
  Widget build(BuildContext context) {
    // Above MaterialApp, so sheets, dialogs and pushed pages reach the data
    return AppDataScope(
      data: widget.data,
      child: ListenableBuilder(
        listenable: Listenable.merge([theme, portal]),
        builder: (context, _) => MaterialApp(
          navigatorKey: _navigator,
          title: BrandManifest.name,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: theme.value.mode,
          builder: (context, child) => SystemBars(
            child: OpeningAnimation(child: child ?? const SizedBox.shrink()),
          ),
          home: _home(),
        ),
      ),
    );
  }
}
