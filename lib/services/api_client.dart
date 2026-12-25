import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import 'local_api.dart';
import 'token_storage.dart';

/// Error dari API dengan pesan yang siap ditampilkan ke pengguna.
class ApiException implements Exception {
  final String message;
  final int? statusCode;

  const ApiException(this.message, {this.statusCode});

  /// Token sudah tidak berlaku, pengguna harus login ulang.
  bool get isUnauthorized => statusCode == 401;

  @override
  String toString() => message;
}

/// Satu pintu untuk semua request ke REST API.
/// Header API key dan Bearer token dipasang di sini.
class ApiClient {
  ApiClient._();

  static const Duration _timeout = Duration(seconds: 20);

  // Selama alamat API kosong, request dilayani data lokal di LocalApi.
  static http.Client _http = ApiConfig.baseUrl.isEmpty
      ? LocalApi()
      : http.Client();
  static String _baseUrl = ApiConfig.baseUrl.isEmpty
      ? 'http://lokal'
      : ApiConfig.baseUrl;
  static Future<bool>? _refreshing;

  @visibleForTesting
  static void configure({required http.Client client, String? baseUrl}) {
    _http = client;
    if (baseUrl != null) _baseUrl = baseUrl;
  }

  static Future<dynamic> get(String path, {Map<String, String>? query}) =>
      _send('GET', path, query: query);

  static Future<dynamic> post(
    String path,
    Map<String, dynamic> body, {
    bool withToken = true,
  }) => _send('POST', path, body: body, withToken: withToken);

  static Future<dynamic> put(String path, Map<String, dynamic> body) =>
      _send('PUT', path, body: body);

  static Future<dynamic> patch(String path, Map<String, dynamic> body) =>
      _send('PATCH', path, body: body);

  static Future<dynamic> delete(String path) => _send('DELETE', path);

  static Future<dynamic> _send(
    String method,
    String path, {
    Map<String, dynamic>? body,
    Map<String, String>? query,
    bool withToken = true,
  }) async {
    var response = await _request(method, path, body, query, withToken);

    // Access token habis: tukar refresh token sekali, lalu ulangi request.
    if (response.statusCode == 401 && withToken) {
      if (await _refreshToken()) {
        response = await _request(method, path, body, query, withToken);
      }
    }

    return _parse(response);
  }

  static Future<http.Response> _request(
    String method,
    String path,
    Map<String, dynamic>? body,
    Map<String, String>? query,
    bool withToken,
  ) async {
    final uri = Uri.parse('$_baseUrl$path').replace(queryParameters: query);
    final request = http.Request(method, uri)
      ..headers['Accept'] = 'application/json'
      ..headers['X-API-KEY'] = ApiConfig.apiKey;

    if (body != null) {
      request.headers['Content-Type'] = 'application/json';
      request.body = jsonEncode(body);
    }

    if (withToken) {
      final token = await TokenStorage.accessToken();
      if (token != null) request.headers['Authorization'] = 'Bearer $token';
    }

    try {
      return await _http
          .send(request)
          .then(http.Response.fromStream)
          .timeout(_timeout);
    } on TimeoutException {
      throw const ApiException('Server terlalu lama merespons. Coba lagi.');
    } on http.ClientException {
      throw const ApiException(
        'Gagal terhubung ke server. Periksa koneksi internet.',
      );
    }
  }

  /// Beberapa request bisa kena 401 bersamaan. Semuanya menunggu satu proses
  /// refresh yang sama karena refresh token hanya bisa dipakai sekali.
  static Future<bool> _refreshToken() {
    return _refreshing ??= _doRefresh().whenComplete(() => _refreshing = null);
  }

  static Future<bool> _doRefresh() async {
    final refreshToken = await TokenStorage.refreshToken();
    if (refreshToken == null) return false;

    final response = await _request(
      'POST',
      '/refresh',
      {'refresh_token': refreshToken},
      null,
      false,
    );
    if (response.statusCode != 200) return false;

    final data = (_parse(response) as Map<String, dynamic>)['data'];
    await TokenStorage.save(
      accessToken: data['access_token'] as String,
      refreshToken: data['refresh_token'] as String,
    );
    return true;
  }

  static dynamic _parse(http.Response response) {
    dynamic data;
    if (response.body.isNotEmpty) {
      try {
        data = jsonDecode(response.body);
      } on FormatException {
        throw ApiException(
          'Respons server tidak dikenali (${response.statusCode}).',
          statusCode: response.statusCode,
        );
      }
    }

    if (response.statusCode >= 200 && response.statusCode < 300) return data;

    throw ApiException(
      _errorMessage(data, response.statusCode),
      statusCode: response.statusCode,
    );
  }

  static String _errorMessage(dynamic data, int statusCode) {
    if (statusCode >= 500) return 'Server sedang bermasalah ($statusCode).';
    if (data is Map<String, dynamic>) {
      // Validasi Laravel: {"errors": {"code": ["pesan"]}}
      final errors = data['errors'];
      if (errors is Map && errors.isNotEmpty) {
        final first = errors.values.first;
        if (first is List && first.isNotEmpty) return first.first.toString();
      }
      if (data['message'] is String) return data['message'] as String;
    }
    return 'Permintaan gagal ($statusCode).';
  }
}
