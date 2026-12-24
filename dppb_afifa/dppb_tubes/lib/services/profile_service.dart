import 'dart:convert';
import '../models/profile_model.dart';
import 'api_client.dart';

typedef ProfileList = List<ProfileModel>;

// Syarat PDF (Indikator 3 - CRUD Lengkap Resource 2: Profile):
// Menangani GET (daftar & detail), POST (tambah), PUT (ubah), dan DELETE (hapus)
// ke endpoint /api/v1/profiles.
class ProfileService {
  // READ ALL: mengambil profil milik user login (GET /api/v1/profiles)
  static Future<ProfileList> getAll() async {
    final response = await ApiClient.get('/profiles');

    if (response.statusCode == 200) {
      final json = jsonDecode(response.body);
      final List items = json['data'] ?? [];
      return items.map((item) => ProfileModel.fromJson(item)).toList();
    }

    throw Exception('Gagal memuat profil (${response.statusCode}).');
  }

  // READ DETAIL: mengambil satu profil berdasarkan id (GET /api/v1/profiles/{id})
  static Future<ProfileModel> getById(int id) async {
    final response = await ApiClient.get('/profiles/$id');

    if (response.statusCode == 200) {
      final json = jsonDecode(response.body);
      return ProfileModel.fromJson(json['data']);
    }

    throw Exception('Detail profil tidak ditemukan (${response.statusCode}).');
  }

  // CREATE: membuat data profil baru (POST /api/v1/profiles)
  static Future<ProfileModel> create(ProfileModel profile) async {
    final response = await ApiClient.post(
      '/profiles',
      body: profile.toJson(),
    );

    if (response.statusCode == 201) {
      final json = jsonDecode(response.body);
      return ProfileModel.fromJson(json['data']);
    }

    throw Exception('Gagal membuat profil (${response.statusCode}).');
  }

  // UPDATE: memperbarui data profil (PUT /api/v1/profiles/{id})
  static Future<ProfileModel> update(int id, ProfileModel profile) async {
    final response = await ApiClient.put(
      '/profiles/$id',
      body: profile.toJson(),
    );

    if (response.statusCode == 200) {
      final json = jsonDecode(response.body);
      return ProfileModel.fromJson(json['data']);
    }

    throw Exception('Gagal mengubah profil (${response.statusCode}).');
  }

  // DELETE: menghapus data profil (DELETE /api/v1/profiles/{id})
  static Future<void> delete(int id) async {
    final response = await ApiClient.delete('/profiles/$id');

    if (response.statusCode != 200) {
      throw Exception('Gagal menghapus profil (${response.statusCode}).');
    }
  }
}
