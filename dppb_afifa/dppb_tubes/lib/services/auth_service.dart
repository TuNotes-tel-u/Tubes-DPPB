import 'dart:convert';
import '../models/user_model.dart';
import '../utils/notes_repository.dart';
import '../utils/token_storage.dart';
import 'api_client.dart';

// Syarat PDF (Indikator 3 & Login/Token):
// Login mengirim email & password ke endpoint API (POST),
// menyimpan token ke perangkat, dan logout menghapus token.
class AuthService {
  // Mengembalikan null jika berhasil, atau pesan error jika gagal
  static Future<String?> login({
    required String email,
    required String password,
  }) async {
    try {
      // POST /login tidak butuh token lama (useToken: false)
      final response = await ApiClient.post(
        '/login',
        useToken: false,
        body: {
          'email': email.trim(),
          'password': password,
        },
      );

      final json = jsonDecode(response.body);

      if (response.statusCode == 200) {
        final data = json['data'];
        final token = data['access_token'];

        // Syarat PDF: simpan token di perangkat (bukan di-hardcode)
        await TokenStorage.saveToken(token);

        // Simpan data user yang sedang login agar bisa dipakai di halaman lain
        NotesRepository.currentUser = UserModel.fromJson(data['user']);
        return null;
      }

      // Pesan error dari backend jika email/password salah
      return json['message'] ?? 'Login gagal (${response.statusCode}).';
    } catch (e) {
      return 'Gagal terhubung ke server. Cek koneksi atau URL API.';
    }
  }

  // Syarat PDF (Logout): hapus token di perangkat lalu kembali ke halaman login
  static Future<void> logout() async {
    try {
      await ApiClient.post('/logout');
    } catch (_) {
      // Kalau server sedang error, token lokal tetap harus dihapus
    }
    await TokenStorage.clearToken();
  }
}
