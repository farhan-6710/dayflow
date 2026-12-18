import 'package:material_ui/material_ui.dart';

import 'package:dayflow/models/client.dart';
import 'package:dayflow/widgets/details_panel.dart';

/// The client's Overview tab: contact and portal details.
class ClientOverview extends StatelessWidget {
  const ClientOverview({super.key, required this.client});

  final Client client;

  @override
  Widget build(BuildContext context) {
    final secondary = [
      client.secondaryContact,
      client.secondaryNumber,
    ].where((part) => part.isNotEmpty).join(' · ');
    return DetailsPanel(
      title: 'Client Details',
      rows: [
        (
          icon: Icons.person_outline_rounded,
          label: 'Contact',
          value: client.contact,
        ),
        (icon: Icons.mail_outline_rounded, label: 'Email', value: client.email),
        (
          icon: Icons.phone_iphone_rounded,
          label: 'Mobile',
          value: client.mobile,
        ),
        (
          icon: Icons.person_add_alt_outlined,
          label: 'Secondary',
          value: secondary,
        ),
        (icon: Icons.language_rounded, label: 'Website', value: client.website),
        (
          icon: Icons.toggle_on_outlined,
          label: 'Status',
          value: client.isActive ? 'Active' : 'Inactive',
        ),
        (
          icon: Icons.key_outlined,
          label: 'Portal Access',
          value: switch (client) {
            Client(hasPortalAccess: false) => 'Off',
            Client(hasSignedIn: true) => 'On, connected',
            _ => 'On, not signed in yet',
          },
        ),
      ],
    );
  }
}
