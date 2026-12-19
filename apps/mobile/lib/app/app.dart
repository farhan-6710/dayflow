import 'package:material_ui/material_ui.dart';

import 'package:dayflow/app/app_shell.dart';
import 'package:dayflow/app/system_bars.dart';
import 'package:dayflow/constants/brand_manifest.dart';
import 'package:dayflow/data/app_data.dart';
import 'package:dayflow/features/auth/sign_in_screen.dart';
import 'package:dayflow/services/api_client.dart';
import 'package:dayflow/services/auth_service.dart';
import 'package:dayflow/theme/app_theme.dart';
import 'package:dayflow/widgets/app_toast.dart';

/// The root widget: shows Sign in or the app, and loads or clears [data] when
/// someone signs in or out.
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
    _userId == null ? widget.data.clear() : widget.data.start();
    api.session.addListener(_onSession);
    authLinkMessage.addListener(_showLinkMessage);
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
    _lifecycle.dispose();
    widget.data.dispose();
    super.dispose();
  }

  void _onSession() {
    final session = api.session.value;
    // The same person with a renewed login. Only the email can be new
    if (session != null && session.userId == _userId) {
      return widget.data.showLogin(session);
    }
    setState(() => _userId = session?.userId);
    widget.data.clear();
    if (session != null) return widget.data.start();
    // Signed out, or the login ended: close the pages on top of Sign in
    _navigator.currentState?.popUntil((route) => route.isFirst);
  }

  /// Says how a Google sign-in or email link went.
  void _showLinkMessage() {
    final message = authLinkMessage.value;
    final context = _navigator.currentContext;
    if (message == null || context == null) return;
    showAppToast(context, message);
    authLinkMessage.value = null;
  }

  @override
  Widget build(BuildContext context) {
    // Above MaterialApp, so sheets, dialogs and pushed pages reach the data
    return AppDataScope(
      data: widget.data,
      child: ValueListenableBuilder(
        valueListenable: widget.data.themeMode,
        builder: (context, themeMode, _) => MaterialApp(
          navigatorKey: _navigator,
          title: BrandManifest.name,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: themeMode,
          builder: (context, child) =>
              SystemBars(child: child ?? const SizedBox.shrink()),
          home: _userId == null ? const SignInScreen() : const AppShell(),
        ),
      ),
    );
  }
}
