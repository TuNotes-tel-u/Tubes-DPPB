import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:proyek_asesment2_dppb/services/api_client.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Server tiruan di memori untuk widget test.
class FakeApi {
  final List<http.Request> requests = [];
  final List<Map<String, dynamic>> courses = [
    {
      'id': 1,
      'semester_id': 1,
      'name': 'Kalkulus II',
      'code': 'MAT201',
      'sks': 3,
      'lecturer_name': null,
      'location': null,
      'start_date': null,
      'link': null,
      'status': 'active',
    },
  ];
  final List<Map<String, dynamic>> entries = [
    {
      'id': 1,
      'type': 'note',
      'title': 'Integral',
      'content': 'Isi catatan',
      'entry_date': '2026-10-15',
      'is_done': false,
    },
  ];

  final List<Map<String, dynamic>> readings = [
    {
      'id': 1,
      'note_title': 'Algoritma dan Struktur Data',
      'status': 'Sedang Dipelajari',
      'progress': 50,
      'target_date': '2026-12-30',
    },
  ];
  final List<Map<String, dynamic>> profiles = [];

  /// Token yang dianggap masih berlaku.
  String validToken = 'token-1';
  bool refreshWorks = true;

  void install({String? token = 'token-1'}) {
    SharedPreferences.setMockInitialValues({
      'access_token': ?token,
      if (token != null) 'refresh_token': 'refresh-1',
    });
    ApiClient.configure(
      client: MockClient(_handle),
      baseUrl: 'https://api.test/api/v1',
    );
  }

  http.Response _json(Object? body, [int status = 200]) =>
      http.Response(jsonEncode(body), status);

  Future<http.Response> _handle(http.Request request) async {
    requests.add(request);
    final path = request.url.path.replaceFirst('/api/v1', '');
    final body = request.body.isEmpty
        ? <String, dynamic>{}
        : jsonDecode(request.body) as Map<String, dynamic>;

    if (path == '/login') {
      if (body['password'] != 'rahasia123') {
        return _json({'message': 'Email atau password salah.'}, 401);
      }
      return _json({
        'data': {
          'user': {'id': 1, 'name': 'Tes', 'email': 'tes@a.id'},
          'access_token': 'token-1',
          'refresh_token': 'refresh-1',
        },
      });
    }
    if (path == '/refresh') {
      if (!refreshWorks) return _json({'message': 'Sesi habis.'}, 401);
      return _json({
        'data': {'access_token': validToken, 'refresh_token': 'refresh-2'},
      });
    }
    if (request.headers['Authorization'] != 'Bearer $validToken') {
      return _json({'message': 'Token tidak valid.'}, 401);
    }

    if (path == '/me') {
      return _json({
        'data': {'id': 1, 'name': 'Tes', 'email': 'tes@a.id'},
      });
    }
    if (path == '/logout') return _json({'status': 'success'});
    if (path == '/semesters') {
      return _json([
        {'id': 1, 'nama': '2026 Ganjil'},
      ]);
    }
    if (path.contains('/entries')) {
      return _crud(request, path, body, entries, (list) {
        final type = request.url.queryParameters['type'];
        return list.where((e) => e['type'] == type).toList();
      });
    }
    if (path.startsWith('/readings') || path.startsWith('/profiles')) {
      final response = _crud(
        request,
        path,
        body,
        path.startsWith('/readings') ? readings : profiles,
        (list) => list,
      );
      // Kedua endpoint ini membungkus hasilnya di dalam "data"
      return response.statusCode == 204
          ? response
          : _json({'data': jsonDecode(response.body)}, response.statusCode);
    }
    return _crud(
      request,
      path,
      body,
      courses,
      (list) => {'data': list, 'last_page': 1},
    );
  }

  http.Response _crud(
    http.Request request,
    String path,
    Map<String, dynamic> body,
    List<Map<String, dynamic>> data,
    Object Function(List<Map<String, dynamic>>) wrapList,
  ) {
    final id = int.tryParse(path.split('/').last);
    final index = data.indexWhere((e) => e['id'] == id);
    switch (request.method) {
      case 'POST':
        final item = {...body, 'id': data.length + 1};
        data.add(item);
        return _json(item, 201);
      case 'PUT' || 'PATCH':
        data[index] = {...data[index], ...body};
        return _json(data[index]);
      case 'DELETE':
        data.removeAt(index);
        return http.Response('', 204);
      default:
        return _json(id == null ? wrapList(data) : data[index]);
    }
  }
}
