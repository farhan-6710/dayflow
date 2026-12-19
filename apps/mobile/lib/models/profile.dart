/// The signed-in person, as the app shows them.
class Profile {
  const Profile({
    required this.name,
    required this.email,
    required this.memberSince,
  });

  /// From the `user` that the API sends with a login.
  factory Profile.fromLogin(Map<String, dynamic> user) {
    final email = user['email'] as String? ?? '';
    return Profile(
      name: user['full_name'] as String? ?? email,
      email: email,
      memberSince: DateTime.parse(user['created_at'] as String).toLocal(),
    );
  }

  final String name;
  final String email;
  final DateTime memberSince;

  /// Up to two initials for the avatar: "Demo User" is "DU".
  String get initials {
    final words = name.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty);
    final letters = words.take(2).map((word) => word[0].toUpperCase()).join();
    return letters.isEmpty ? '?' : letters;
  }

  Profile copyWith({String? name}) =>
      Profile(name: name ?? this.name, email: email, memberSince: memberSince);
}
