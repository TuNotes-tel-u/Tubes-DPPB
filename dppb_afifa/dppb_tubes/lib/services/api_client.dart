import 'dart:convert';
import 'package:http/http.dart' as http;
import '../utils/api_config.dart';
import '../utils/token_storage.dart';

// Alias supaya tipe data header lebih singkat & gampang dibaca
typedef HeaderMap = Map<String, String>;

// Syarat PDF (Indikator 6 - Aspek Modular):
// Pemanggilan HTTP API dipisah ke folder services/, tidak dicampur di widget halaman.
// Syarat PDF (Indikator 3 - HTTP & Token):
// Menggunakan package `http` dan mengirim header `Authorization: Bearer <token>`.
class ApiClient {
  // Membuat header wajib sesuai aturan backend Laravel PABW (X-API-KEY + Bearer token)
  static Future<HeaderMap> _headers({bool useToken = true}) async {
    final HeaderMap headers = {
      'Accept': 'application/json',
      'Content-Type': 'application/json',
      'X-API-KEY': ApiConfig.apiKey,
    };

    if (useToken) {
      final token = await TokenStorage.getToken();
      if (token != null && token.isNotEmpty) {
        // Syarat PDF: token dikirim di header Authorization: Bearer <token>
        headers['Authorization'] = 'Bearer $token';
      }
    }

    return headers;
  }

  // Method GET: untuk mengambil daftar atau detail data dari API
  static Future<http.Response> get(String endpoint) async {
    return http.get(
      Uri.parse('${ApiConfig.baseUrl}$endpoint'),
      headers: await _headers(),
    );
  }

  // Method POST: untuk login, register, atau tambah data baru
  static Future<http.Response> post(
    String endpoint, {
    Map<String, dynamic>? body,
    bool useToken = true,
  }) async {
    return http.post(
      Uri.parse('${ApiConfig.baseUrl}$endpoint'),
      headers: await _headers(useToken: useToken),
      body: body != null ? jsonEncode(body) : null,
    );
  }

  // Method PUT: untuk mengubah data yang sudah ada
  static Future<http.Response> put(
    String endpoint, {
    Map<String, dynamic>? body,
  }) async {
    return http.put(
      Uri.parse('${ApiConfig.baseUrl}$endpoint'),
      headers: await _headers(),
      body: body != null ? jsonEncode(body) : null,
    );
  }

  // Method DELETE: untuk menghapus data di server
  static Future<http.Response> delete(String endpoint) async {
    return http.delete(
      Uri.parse('${ApiConfig.baseUrl}$endpoint'),
      headers: await _headers(),
    );
  }
}
