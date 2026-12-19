/// Which projects the list shows.
enum StatusFilter {
  all,
  active,
  inactive;

  bool matches({required bool isActive}) => switch (this) {
    StatusFilter.all => true,
    StatusFilter.active => isActive,
    StatusFilter.inactive => !isActive,
  };
}
