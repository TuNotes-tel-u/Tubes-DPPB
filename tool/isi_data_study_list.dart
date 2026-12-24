// Mengisi data contoh Study List lewat REST API: 1 semester, 24 mata kuliah,
// lalu 20 catatan dan 5 tugas di mata kuliah pertama.
//
// Email dan password akun dibaca dari environment variable:
//   $env:TUNOTES_EMAIL="..."; $env:TUNOTES_PASSWORD="..."
//   dart run tool/isi_data_study_list.dart
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

const courses = [
  'Pengembangan Aplikasi Web',
  'Pemrograman Perangkat Bergerak',
  'Basis Data II',
  'Analisis Perancangan Sistem',
  'Statistika Terapan',
  'Kewirausahaan',
  'Pemrograman Berorientasi Objek',
  'Struktur Data',
  'Jaringan Komputer',
  'Sistem Operasi',
  'Matematika Diskrit',
  'Kalkulus',
  'Bahasa Inggris',
  'Interaksi Manusia dan Komputer',
  'Keamanan Informasi',
  'Manajemen Proyek',
  'Sistem Informasi Akuntansi',
  'Proses Bisnis',
  'Data Mining',
  'Komputasi Awan',
  'Pengujian Perangkat Lunak',
  'Etika Profesi',
  'Tata Kelola TI',
  'Pancasila',
];

Future<void> main() async {
  final env = jsonDecode(File('env.json').readAsStringSync()) as Map;
  final baseUrl = env['API_BASE_URL'] as String;
  final email = Platform.environment['TUNOTES_EMAIL'];
  final password = Platform.environment['TUNOTES_PASSWORD'];
  if (email == null || password == null) {
    stderr.writeln('Isi dulu TUNOTES_EMAIL dan TUNOTES_PASSWORD.');
    exit(1);
  }

  final headers = {
    'Accept': 'application/json',
    'Content-Type': 'application/json',
    'X-API-KEY': env['API_KEY'] as String,
  };

  Future<Map<String, dynamic>> post(String path, Map body) async {
    final response = await http.post(
      Uri.parse('$baseUrl$path'),
      headers: headers,
      body: jsonEncode(body),
    );
    if (response.statusCode >= 300) {
      stderr.writeln('$path gagal (${response.statusCode}): ${response.body}');
      exit(1);
    }
    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  final login = await post('/login', {'email': email, 'password': password});
  headers['Authorization'] = 'Bearer ${login['data']['access_token']}';

  final semester = await post('/semesters', {'nama': 'Semester 3 - 2026'});

  int? firstCourseId;
  for (final (i, name) in courses.indexed) {
    final course = await post('/study-list', {
      'semester_id': semester['id'],
      'code': 'SI${301 + i}',
      'name': name,
      'sks': 2 + i % 3,
      'location': 'Ruang ${i % 5 + 1}.0${i % 9 + 1}',
      'start_date': '2026-09-14',
    });
    firstCourseId ??= course['id'] as int;
  }

  for (var i = 1; i <= 20; i++) {
    await post('/study-list/$firstCourseId/entries', {
      'type': 'note',
      'title': 'Catatan pertemuan $i',
      'content': 'Ringkasan materi pertemuan $i.',
      'entry_date': '2026-10-${i.toString().padLeft(2, '0')}',
    });
  }
  for (var i = 1; i <= 5; i++) {
    await post('/study-list/$firstCourseId/entries', {
      'type': 'homework',
      'title': 'Tugas modul $i',
      'entry_date': '2026-12-${(i + 20).toString()}',
    });
  }
  stdout.writeln('Selesai: ${courses.length} mata kuliah dan 25 entri.');
}
