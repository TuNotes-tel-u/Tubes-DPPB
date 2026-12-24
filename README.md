# TuNotes (Tubes DPPB)

Aplikasi Flutter untuk mengelola catatan dan rencana belajar. Data diambil dari REST API Laravel hasil Tubes PABW: https://github.com/TuNotes-tel-u/Tubes-PABW

URL API: (isi alamat hosting kelompok)

## Anggota dan pembagian tugas

| Nama | NIM | CRUD 1 | CRUD 2 | Halaman |
|---|---|---|---|---|
| Naufal Azmi Alghifari | 607012500063 | Study List, `/study-list` | Catatan dan tugas mata kuliah, `/study-list/{id}/entries` | Study List, Detail Mata Kuliah, Form Mata Kuliah, Detail Catatan/Tugas, Form Catatan/Tugas |
| Muhammad Reeyhan | | | | |
| Afifa | | | | |

Method yang dipakai di bagian Naufal:

| Endpoint | GET | POST | PUT/PATCH | DELETE |
|---|---|---|---|---|
| `/study-list` | Study List, Detail | Form tambah | Form edit (PUT) | Menu titik tiga di kartu |
| `/study-list/{id}/entries` | Detail Mata Kuliah | Form tambah | Form edit (PUT), tandai tugas selesai (PATCH) | Tombol hapus |

## Cara menjalankan

1. Salin `env.example.json` menjadi `env.json`, lalu isi alamat API dan API key. File `env.json` tidak ikut di-commit.
2. Jalankan:

```
flutter pub get
flutter run --dart-define-from-file=env.json
```

Build APK juga harus memakai `--dart-define-from-file=env.json`.

Untuk mengisi data contoh Study List (24 mata kuliah), lihat petunjuk di `tool/isi_data_study_list.dart`.

## Login

Halaman login memanggil `POST /login`. Token disimpan di `shared_preferences` dan dikirim di setiap request sebagai `Authorization: Bearer <token>`. Saat logout, token dihapus dan aplikasi kembali ke halaman login.

Halaman lain bisa memanggil API lewat `ApiClient` di `lib/services/api_client.dart`. Header API key dan token sudah dipasang otomatis.
