import 'package:dayflow/constants/app_assets.dart';
import 'package:dayflow/data/app_data_scope.dart';
import 'package:dayflow/data/portal_store.dart';
import 'package:dayflow/data/query.dart';
import 'package:dayflow/features/auth/auth_error.dart';
import 'package:dayflow/models/app_portal.dart';
import 'package:dayflow/services/auth_service.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/theme/app_text_styles.dart';
import 'package:dayflow/widgets/loading_button_label.dart';
import 'package:material_ui/material_ui.dart';

/// The client portal for someone no freelancer has given access, as on web.
class NotAClient extends StatefulWidget {
  const NotAClient({super.key, required this.isClient});

  final Query<bool> isClient;

  @override
  State<NotAClient> createState() => _NotAClientState();
}

class _NotAClientState extends State<NotAClient> {
  static const _noMatch =
      'Still no access. Ask your freelancer to check your email address and '
      'turn on Portal access.';
  bool _isLoading = false;
  String? _problem;

  /// The portal opens by itself once there is access.
  Future<void> _retry() async {
    setState(() {
      _isLoading = true;
      _problem = null;
    });
    await widget.isClient.load();
    if (!mounted) return;
    setState(() {
      _isLoading = false;
      _problem = widget.isClient.error ?? _noMatch;
    });
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final email = AppDataScope.of(context).profile.data?.email ?? 'this email';
    const size = Size.fromHeight(AppSizes.tapTarget);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpace.xl),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                spacing: AppSpace.md,
                children: [
                  Image.asset(
                    AppAssets.pictureFor(
                      'illo-not-a-client',
                      Theme.of(context).brightness,
                    ),
                    height: 170,
                    excludeFromSemantics: true,
                  ),
                  Text(
                    "This account isn't linked to a client",
                    textAlign: TextAlign.center,
                    style: AppTextStyles.bannerTitle.copyWith(
                      color: palette.foreground,
                    ),
                  ),
                  Text(
                    'Nobody has given $email portal access. Ask your freelancer '
                    'to use this email and turn on Portal access.',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.body.copyWith(
                      color: palette.mutedForeground,
                    ),
                  ),
                  AuthError(_problem),
                  FilledButton(
                    onPressed: _isLoading ? null : _retry,
                    style: FilledButton.styleFrom(minimumSize: size),
                    child: LoadingButtonLabel(
                      'Try again',
                      isLoading: _isLoading,
                    ),
                  ),
                  OutlinedButton(
                    onPressed: () => portal.choose(AppPortal.workspace),
                    style: OutlinedButton.styleFrom(minimumSize: size),
                    child: const Text('Open my workspace'),
                  ),
                  const TextButton(onPressed: logout, child: Text('Sign out')),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
