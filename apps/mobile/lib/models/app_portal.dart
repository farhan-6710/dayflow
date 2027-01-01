/// The two sides of the app: the freelancer in their workspace, or a client in
/// the client portal. Chosen on the sign-in screen or in the menu. The names are
/// saved on the phone and sent to the server, so they stay as they are.
enum AppPortal {
  workspace('Workspace', otherPerson: 'client'),
  client('Client portal', otherPerson: 'freelancer');

  const AppPortal(this.label, {required this.otherPerson});

  final String label;

  /// What the app calls the person on the other side.
  final String otherPerson;

  bool get isClient => this == client;
}
