/// The signed-in account. In this UI-only milestone it lives in memory, so
/// Settings can change the email and password that Sign in checks.
class Profile {
  const Profile({
    required this.name,
    required this.email,
    required this.password,
    required this.memberSince,
  });

  final String name;
  final String email;
  final String password;
  final DateTime memberSince;

  /// Up to two initials for the avatar: "Demo User" is "DU".
  String get initials {
    final words = name.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty);
    final letters = words.take(2).map((word) => word[0].toUpperCase()).join();
    return letters.isEmpty ? '?' : letters;
  }

  Profile copyWith({String? name, String? email, String? password}) => Profile(
    name: name ?? this.name,
    email: email ?? this.email,
    password: password ?? this.password,
    memberSince: memberSince,
  );
}
