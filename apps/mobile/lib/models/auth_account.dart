/// Who is signed in, as the app needs it.
class AuthAccount {
  const AuthAccount({
    required this.id,
    required this.email,
    required this.name,
    required this.memberSince,
  });

  /// From the `user` the API sends with a login.
  factory AuthAccount.fromUser(Map<String, dynamic> user) {
    final email = user['email'] as String? ?? '';
    return AuthAccount(
      id: user['id'] as String,
      email: email,
      name: user['full_name'] as String? ?? email,
      memberSince: DateTime.parse(user['created_at'] as String).toLocal(),
    );
  }

  final String id;
  final String email;
  final String name;
  final DateTime memberSince;
}
