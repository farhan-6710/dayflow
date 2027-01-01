import 'package:dayflow/data/app_data_scope.dart';
import 'package:dayflow/data/query.dart';
import 'package:dayflow/features/portal/not_a_client.dart';
import 'package:dayflow/features/portal/portal_layout.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/widgets/load_view.dart';
import 'package:material_ui/material_ui.dart';

/// Opens the client portal only for someone's client, as on web
/// (`ClientProtectedRoute`). `AppData` checks again each time the app comes back,
/// so access that was taken away closes the portal.
class PortalAccessCheck extends StatefulWidget {
  const PortalAccessCheck({super.key});

  @override
  State<PortalAccessCheck> createState() => _PortalAccessCheckState();
}

class _PortalAccessCheckState extends State<PortalAccessCheck> {
  late final Query<bool> _isClient = AppDataScope.of(context).isClient;

  @override
  void initState() {
    super.initState();
    _isClient.addListener(_closeLostPages);
  }

  @override
  void dispose() {
    _isClient.removeListener(_closeLostPages);
    super.dispose();
  }

  /// No access any more: a project may still be open on top.
  void _closeLostPages() {
    if (_isClient.data == false) {
      Navigator.of(context).popUntil((route) => route.isFirst);
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _isClient,
    builder: (context, _) => switch (_isClient.data) {
      true => const PortalLayout(),
      false => NotAClient(isClient: _isClient),
      // Loading, or the check failed, which says nothing about access
      null => Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(AppSpace.xl),
            child: LoadView(
              queries: [_isClient],
              builder: (_) => const SizedBox.shrink(),
            ),
          ),
        ),
      ),
    },
  );
}
