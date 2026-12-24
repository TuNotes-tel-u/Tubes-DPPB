// Syarat PDF (Nilai Tambah - Parsing Model):
// Mengubah JSON dari /api/v1/profiles menjadi objek Dart (fromJson)
// dan menyiapkan body untuk POST/PUT ke API (toJson).
class ProfileModel {
  final int id;
  final int userId;
  final String bio;
  final String phone;
  final String address;
  final String avatar; // URL gambar (nanti dipakai untuk syarat Image.network di PDF)
  final String birthDate; // Format: YYYY-MM-DD

  const ProfileModel({
    this.id = 0,
    this.userId = 0,
    this.bio = '',
    this.phone = '',
    this.address = '',
    this.avatar = '',
    this.birthDate = '',
  });

  factory ProfileModel.fromJson(Map<String, dynamic> json) {
    final rawBirth = json['birth_date']?.toString() ?? '';
    return ProfileModel(
      id: json['id'] ?? 0,
      userId: json['user_id'] ?? 0,
      bio: json['bio'] ?? '',
      phone: json['phone'] ?? '',
      address: json['address'] ?? '',
      avatar: json['avatar'] ?? '',
      // Potong jam ISO jika backend mengirim "2004-05-10T00:00:00.000000Z"
      birthDate: rawBirth.length >= 10 ? rawBirth.substring(0, 10) : rawBirth,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'bio': bio.trim().isEmpty ? null : bio.trim(),
      'phone': phone.trim().isEmpty ? null : phone.trim(),
      'address': address.trim().isEmpty ? null : address.trim(),
      'avatar': avatar.trim().isEmpty ? null : avatar.trim(),
      'birth_date': birthDate.trim().isEmpty ? null : birthDate.trim(),
    };
  }
}
