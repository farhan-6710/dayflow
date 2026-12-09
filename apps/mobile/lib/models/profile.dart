/// The signed-in account as the app shows it: name and email come from the
/// Supabase session; the password lives only in Supabase Auth.
class Profile {
  const Profile({
    required this.name,
    required this.email,
    required this.memberSince,
  });

  final String name;
  final String email;
  final DateTime memberSince;

  /// Up to two initials for the avatar: "Demo User" is "DU".
  String get initials {
    final words = name.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty);
    final letters = words.take(2).map((word) => word[0].toUpperCase()).join();
    return letters.isEmpty ? '?' : letters;
  }

  Profile copyWith({String? name, String? email}) => Profile(
    name: name ?? this.name,
    email: email ?? this.email,
    memberSince: memberSince,
  );
}
