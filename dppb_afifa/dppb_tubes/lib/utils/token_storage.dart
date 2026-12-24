import 'package:flutter_secure_storage/flutter_secure_storage.dart';

// Syarat PDF (Login & Token):
// Token hasil login disimpan di perangkat (bukan di-hardcode di kode),
// dan dihapus saat pengguna logout.
class TokenStorage {
  static const _storage = FlutterSecureStorage();
  static const _keyToken = 'access_token';

  // Menyimpan token JWT setelah login berhasil
  static Future<void> saveToken(String token) async {
    await _storage.write(key: _keyToken, value: token);
  }

  // Mengambil token yang tersimpan untuk dikirim di header Authorization
  static Future<String?> getToken() async {
    return _storage.read(key: _keyToken);
  }

  // Menghapus token saat user klik Logout
  static Future<void> clearToken() async {
    await _storage.delete(key: _keyToken);
  }
}
