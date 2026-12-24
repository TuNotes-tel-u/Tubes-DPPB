// Syarat PDF (Nilai Tambah - Parsing Model):
// Mengubah data JSON dari API menjadi objek Dart dengan fromJson.
class UserModel {
  final int id;
  final String name;
  final String email;
  final String password;
  final String? username;
  final String role;

  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    this.password = '', // Opsional karena API tidak pernah mengirim password
    this.username,
    this.role = 'user',
  });

  // Dipakai nanti untuk mengecek akses CRUD Badge (khusus admin/super_admin)
  bool get isAdmin => role == 'admin' || role == 'super_admin';

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      username: json['username'],
      role: json['role'] ?? 'user',
    );
  }
}
