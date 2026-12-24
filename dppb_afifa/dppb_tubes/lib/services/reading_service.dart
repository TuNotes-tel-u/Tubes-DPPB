import 'dart:convert';
import '../models/reading.dart';
import 'api_client.dart';

// Alias supaya tipe list lebih rapi dibaca
typedef ReadingList = List<Reading>;

// Syarat PDF (Indikator 3 - CRUD Lengkap Resource 1: Notes Read):
// Menangani GET (daftar & detail), POST (tambah), PUT (ubah), dan DELETE (hapus)
// ke endpoint /api/v1/readings.
class ReadingService {
  // READ ALL: mengambil daftar Notes Read dari API (GET /api/v1/readings)
  static Future<ReadingList> getAll({int page = 1}) async {
    final response = await ApiClient.get('/readings?page=$page');

    if (response.statusCode == 200) {
      final json = jsonDecode(response.body);
      // Backend Laravel memakai paginate(10), jadi list datanya ada di dalam key 'data'
      final List items = json['data'] ?? [];
      return items.map((item) => Reading.fromJson(item)).toList();
    }

    throw Exception('Gagal memuat daftar bacaan (${response.statusCode}).');
  }

  // READ DETAIL: mengambil satu data bacaan berdasarkan id (GET /api/v1/readings/{id})
  static Future<Reading> getById(int id) async {
    final response = await ApiClient.get('/readings/$id');

    if (response.statusCode == 200) {
      final json = jsonDecode(response.body);
      return Reading.fromJson(json);
    }

    throw Exception('Detail bacaan tidak ditemukan (${response.statusCode}).');
  }

  // CREATE: menambah data bacaan baru ke API (POST /api/v1/readings)
  static Future<Reading> create(Reading reading) async {
    final response = await ApiClient.post(
      '/readings',
      body: reading.toJson(),
    );

    if (response.statusCode == 201) {
      final json = jsonDecode(response.body);
      return Reading.fromJson(json['data']);
    }

    throw Exception('Gagal menambah bacaan (${response.statusCode}).');
  }

  // UPDATE: mengubah data bacaan di API (PUT /api/v1/readings/{id})
  static Future<Reading> update(int id, Reading reading) async {
    final response = await ApiClient.put(
      '/readings/$id',
      body: reading.toJson(),
    );

    if (response.statusCode == 200) {
      final json = jsonDecode(response.body);
      return Reading.fromJson(json['data']);
    }

    throw Exception('Gagal mengubah bacaan (${response.statusCode}).');
  }

  // DELETE: menghapus data bacaan dari API (DELETE /api/v1/readings/{id})
  static Future<void> delete(int id) async {
    final response = await ApiClient.delete('/readings/$id');

    if (response.statusCode != 200) {
      throw Exception('Gagal menghapus bacaan (${response.statusCode}).');
    }
  }
}
