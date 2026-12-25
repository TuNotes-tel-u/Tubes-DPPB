import 'dart:convert';

import 'package:http/http.dart' as http;

import '../utils/notes_repository.dart';

/// Pengganti server selama API belum di-hosting.
///
/// Dipakai otomatis kalau API_BASE_URL kosong. Data hanya ada di memori,
/// jadi kembali ke data contoh setiap aplikasi dibuka ulang.
class LocalApi extends http.BaseClient {
  final List<Map<String, dynamic>> _users = [
    {
      'id': 1,
      'name': NotesRepository.registeredUsers.first.name,
      'email': NotesRepository.registeredUsers.first.email,
      'password': NotesRepository.registeredUsers.first.password,
    },
  ];
  late Map<String, dynamic> _currentUser = _users.first;

  final List<Map<String, dynamic>> _semesters = [
    {'id': 1, 'nama': 'Semester 3 - 2026'},
  ];

  final List<Map<String, dynamic>> _courses = [
    for (final (i, name) in _courseNames.indexed)
      {
        'id': i + 1,
        'semester_id': 1,
        'code': 'SI${301 + i}',
        'name': name,
        'sks': 2 + i % 3,
        'location': 'Ruang ${i % 5 + 1}.0${i % 9 + 1}',
        'start_date': '2026-09-14',
        'status': 'active',
      },
  ];

  final List<Map<String, dynamic>> _entries = [
    for (final (i, (title, content)) in _noteContents.indexed)
      {
        'id': i + 1,
        'course_id': 1,
        'type': 'note',
        'title': title,
        'content': content,
        'entry_date': '2026-10-${(i + 1).toString().padLeft(2, '0')}',
        'is_done': false,
      },
    for (var i = 1; i <= 5; i++)
      {
        'id': 100 + i,
        'course_id': 1,
        'type': 'homework',
        'title': 'Tugas modul ${i + 8}',
        'content': null,
        'entry_date': '2026-12-${26 + i}',
        'is_done': false,
      },
  ];

  final List<Map<String, dynamic>> _readings = [
    for (final (i, (title, _)) in _noteContents.indexed)
      _withProgress({
        'id': i + 1,
        'note_title': title,
        'status': const ['Selesai', 'Sedang Dipelajari', 'Belum Dibaca'][i % 3],
        'target_date': '2026-12-${(i % 5 + 26)}',
      }),
  ];

  final List<Map<String, dynamic>> _profiles = [];

  int _nextId = 1000;

  /// Di server, progress Notes Read selalu mengikuti status.
  static Map<String, dynamic> _withProgress(Map<String, dynamic> reading) => {
        ...reading,
        'progress': switch (reading['status']) {
          'Selesai' => 100,
          'Sedang Dipelajari' => 50,
          _ => 0,
        },
      };

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final body = request is http.Request && request.body.isNotEmpty
        ? jsonDecode(request.body) as Map<String, dynamic>
        : <String, dynamic>{};
    final (status, data) = _handle(request.method, request.url, body);
    return http.StreamedResponse(
      Stream.value(utf8.encode(data == null ? '' : jsonEncode(data))),
      status,
      headers: {'content-type': 'application/json; charset=utf-8'},
      request: request,
    );
  }

  (int, Object?) _handle(String method, Uri url, Map<String, dynamic> body) {
    final path = url.pathSegments;
    switch (path) {
      case ['login']:
        return _login(body);
      case ['register']:
        return _register(body);
      case ['me']:
        return (200, {'data': _currentUser});
      case ['logout']:
        return (200, {'status': 'success'});
      case ['semesters']:
        if (method == 'GET') return (200, _semesters);
        if (_semesters.any((s) => s['nama'] == body['nama'])) {
          return _error('Nama semester sudah ada.');
        }
        return _insert(_semesters, body);
      case ['readings']:
        if (method == 'GET') {
          return (200, {'data': _readings.reversed.toList(), 'last_page': 1});
        }
        return _wrap(_insert(_readings, _withProgress(body)));
      case ['readings', final id]:
        final result = _item(
          method,
          _readings,
          int.parse(id),
          body.isEmpty ? body : _withProgress(body),
        );
        return method == 'GET' ? result : _wrap(result);
      case ['profiles']:
        if (method == 'GET') {
          final mine = _profiles
              .where((p) => p['user_id'] == _currentUser['id'])
              .toList();
          return (200, {'data': mine});
        }
        return _wrap(
          _insert(_profiles, {...body, 'user_id': _currentUser['id']}),
        );
      case ['profiles', final id]:
        return _wrap(_item(method, _profiles, int.parse(id), body));
      case ['study-list']:
        if (method == 'GET') {
          final sorted = [..._courses]
            ..sort(
              (a, b) => (a['name'] as String).compareTo(b['name'] as String),
            );
          return (200, {'data': sorted, 'last_page': 1});
        }
        if (_isCodeUsed(body['code'])) return _codeUsed();
        return _insert(_courses, body);
      case ['study-list', final id]:
        final courseId = int.parse(id);
        if (body['code'] != null && _isCodeUsed(body['code'], courseId)) {
          return _codeUsed();
        }
        final result = _item(method, _courses, courseId, body);
        if (method == 'DELETE') {
          _entries.removeWhere((e) => e['course_id'] == courseId);
        }
        return result;
      case ['study-list', final id, 'entries']:
        final courseId = int.parse(id);
        if (method == 'POST') {
          return _insert(_entries, {...body, 'course_id': courseId});
        }
        final type = url.queryParameters['type'];
        return (
          200,
          _entries
              .where((e) => e['course_id'] == courseId && e['type'] == type)
              .toList(),
        );
      case ['study-list', _, 'entries', final id]:
        return _item(method, _entries, int.parse(id), body);
      default:
        return (404, {'message': 'Data tidak ditemukan.'});
    }
  }

  (int, Object?) _login(Map<String, dynamic> body) {
    final user = _users
        .where(
          (u) =>
              u['email'] == body['email'] && u['password'] == body['password'],
        )
        .firstOrNull;
    if (user == null) return (401, {'message': 'Email atau password salah.'});
    _currentUser = user;
    return (
      200,
      {
        'data': {
          'user': user,
          'access_token': 'token-lokal',
          'refresh_token': 'refresh-lokal',
        },
      },
    );
  }

  (int, Object?) _register(Map<String, dynamic> body) {
    if (_users.any((u) => u['email'] == body['email'])) {
      return _error('Email sudah terdaftar.');
    }
    return _insert(_users, body);
  }

  bool _isCodeUsed(Object? code, [int? exceptId]) =>
      _courses.any((c) => c['code'] == code && c['id'] != exceptId);

  (int, Object?) _codeUsed() => _error('Kode mata kuliah sudah dipakai.');

  (int, Object?) _error(String message) => (422, {'message': message});

  /// Endpoint readings dan profiles membungkus hasilnya di dalam "data".
  (int, Object?) _wrap((int, Object?) result) {
    final (status, data) = result;
    return status >= 400 || data == null ? result : (status, {'data': data});
  }

  (int, Object?) _insert(
    List<Map<String, dynamic>> list,
    Map<String, dynamic> body,
  ) {
    final item = {...body, 'id': _nextId++};
    list.add(item);
    return (201, item);
  }

  (int, Object?) _item(
    String method,
    List<Map<String, dynamic>> list,
    int id,
    Map<String, dynamic> body,
  ) {
    final index = list.indexWhere((e) => e['id'] == id);
    if (index == -1) return (404, {'message': 'Data tidak ditemukan.'});
    if (method == 'DELETE') {
      list.removeAt(index);
      return (204, null);
    }
    list[index] = {...list[index], ...body};
    return (200, list[index]);
  }
}

const _courseNames = [
  'Pemrograman Perangkat Bergerak',
  'Pengembangan Aplikasi Web',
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
];

const _noteContents = [
  (
    'Pengenalan Dart',
    'Dart adalah bahasa pemrograman yang dipakai Flutter. Dart mendukung null '
        'safety, jadi variabel tidak boleh berisi null kecuali ditandai dengan '
        'tanda tanya. Program Dart dimulai dari fungsi main.',
  ),
  (
    'Variabel dan tipe data',
    'Tipe data dasar di Dart adalah int, double, String, dan bool. Kata kunci '
        'final dipakai untuk nilai yang diisi sekali saat program berjalan. '
        'Kata kunci const dipakai untuk nilai yang sudah pasti saat kompilasi.',
  ),
  (
    'Percabangan dan perulangan',
    'Percabangan memakai if atau switch. Perulangan memakai for, while, atau '
        'for-in untuk membaca isi List satu per satu.',
  ),
  (
    'Collection',
    'List menyimpan data berurutan. Set menyimpan data yang tidak boleh sama. '
        'Map menyimpan pasangan key dan value.',
  ),
  (
    'Class dan object',
    'Class adalah cetakan untuk membuat object. Constructor dijalankan saat '
        'object dibuat. Atribut private di Dart diawali garis bawah.',
  ),
  (
    'Inheritance',
    'Inheritance membuat class anak mewarisi atribut dan method class induk '
        'dengan kata kunci extends. Method induk bisa diganti dengan override.',
  ),
  (
    'Exception',
    'Exception adalah kesalahan saat program berjalan. Kesalahan ditangani '
        'dengan try dan catch. Blok finally selalu dijalankan.',
  ),
  (
    'Struktur proyek Flutter',
    'Kode aplikasi ditulis di folder lib. File pubspec.yaml berisi daftar '
        'package dan aset. Folder android berisi pengaturan khusus Android.',
  ),
  (
    'Widget',
    'Semua tampilan di Flutter disusun dari widget. StatelessWidget dipakai '
        'untuk tampilan yang tidak berubah. StatefulWidget dipakai untuk '
        'tampilan yang berubah lewat setState. Widget disusun bertingkat dan '
        'membentuk widget tree.',
  ),
  (
    'Layout',
    'Row menyusun widget ke samping dan Column menyusun ke bawah. Expanded '
        'mengisi sisa ruang supaya tidak overflow. Stack menumpuk widget.',
  ),
  (
    'ListView dan GridView',
    'ListView.builder membuat item hanya saat akan tampil di layar, jadi cocok '
        'untuk data yang banyak. GridView.builder menampilkan data dalam kolom.',
  ),
  (
    'Navigasi',
    'Navigator.push membuka halaman baru di atas halaman lama. Navigator.pop '
        'menutup halaman dan bisa mengirim data kembali. Named route membuat '
        'nama untuk setiap halaman.',
  ),
  (
    'Dialog dan SnackBar',
    'AlertDialog dipakai untuk konfirmasi, misalnya sebelum menghapus data. '
        'SnackBar menampilkan pesan singkat di bawah layar.',
  ),
  (
    'Form dan validasi',
    'TextFormField punya validator untuk memeriksa isian. Validator mengembalikan '
        'pesan kesalahan atau null kalau isian benar. Controller harus dibuang '
        'di method dispose.',
  ),
  (
    'Asynchronous',
    'Future adalah hasil yang baru ada nanti. Kata kunci await menunggu Future '
        'selesai tanpa membuat aplikasi macet.',
  ),
  (
    'HTTP GET',
    'Method GET dipakai untuk mengambil data dari server. Respons berupa JSON '
        'diubah dengan jsonDecode lalu dimasukkan ke model.',
  ),
  (
    'HTTP POST, PUT, DELETE',
    'POST menambah data baru. PUT mengubah data yang sudah ada. DELETE '
        'menghapus data. Kode 201 berarti data berhasil dibuat.',
  ),
  (
    'JSON dan model',
    'Method fromJson mengubah JSON menjadi object. Method toJson mengubah object '
        'menjadi JSON sebelum dikirim ke server.',
  ),
  (
    'Token login',
    'Setelah login, server memberi token. Token disimpan di shared_preferences '
        'dan dikirim lewat header Authorization. Token dihapus saat logout.',
  ),
  (
    'Build APK',
    'Perintah flutter build apk membuat file APK. Izin INTERNET harus ada di '
        'AndroidManifest supaya aplikasi bisa memanggil API.',
  ),
];
