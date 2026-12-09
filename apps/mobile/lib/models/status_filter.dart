/// The status filters shared by Projects and Clients.
enum StatusFilter {
  all,
  active,
  inactive;

  /// Whether an item with this active flag shows under the filter.
  bool matches({required bool isActive}) => switch (this) {
    StatusFilter.all => true,
    StatusFilter.active => isActive,
    StatusFilter.inactive => !isActive,
  };
}
