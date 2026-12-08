class UserModel {
  final int id;
  final String name;
  final String email;
  final String password;

  /// Opsional, dipakai sebagai alternatif login selain email.
  final String? username;

  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.password,
    this.username,
  });
}