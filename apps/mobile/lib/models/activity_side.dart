/// Who uses the app here: the freelancer in their workspace, or a client in the
/// client portal.
enum ActivitySide {
  workspace('client'),
  client('freelancer');

  const ActivitySide(this.other);

  /// What the app calls the person on the other side.
  final String other;

  bool get isClient => this == client;
}
