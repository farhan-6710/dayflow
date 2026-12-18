import 'package:material_ui/material_ui.dart';

import 'package:dayflow/data/app_data.dart';
import 'package:dayflow/data/portal_data.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/widgets/app_empty_state.dart';
import 'package:dayflow/widgets/page_scaffold.dart';

/// A tab of the client portal: shows [children] once the portal is open, and
/// otherwise says why it isn't. Pull down to load again.
class PortalGate extends StatelessWidget {
  const PortalGate({super.key, required this.title, required this.children});

  final String title;

  /// Built only while the portal is open.
  final List<Widget> Function(BuildContext context, PortalData portal) children;

  @override
  Widget build(BuildContext context) {
    final data = AppDataScope.of(context);
    final portal = data.portal;
    return ListenableBuilder(
      listenable: Listenable.merge([portal.changes, data.account.profile]),
      builder: (context, _) => PageScaffold(
        title: title,
        onRefresh: portal.load,
        children: switch (portal.status.value) {
          PortalStatus.open => children(context, portal),
          PortalStatus.loading => const [
            Padding(
              padding: EdgeInsets.all(AppSpace.xxl),
              child: Center(child: CircularProgressIndicator()),
            ),
          ],
          PortalStatus.notAClient => [
            AppEmptyState(
              icon: Icons.lock_outline_rounded,
              title: "This account isn't linked to a client",
              message:
                  'Ask your freelancer to use '
                  '${data.account.profile.value.email} and turn on portal '
                  'access.',
            ),
          ],
          PortalStatus.failed => const [
            AppEmptyState(
              icon: Icons.cloud_off_outlined,
              title: 'The portal did not load',
              message: 'Check your connection and pull down to try again.',
            ),
          ],
        },
      ),
    );
  }
}
