/// Anything kept in a `ListStore`: it needs a stable id to be found again.
abstract interface class HasId {
  String get id;
}
