/// Alamat dan API key REST API TuNotes (hasil Tubes PABW).
///
/// Nilainya diisi saat menjalankan aplikasi supaya API key tidak ikut
/// ter-commit ke repo publik:
///   flutter run --dart-define-from-file=env.json
/// Contoh isi file ada di env.example.json.
class ApiConfig {
  static const String baseUrl = String.fromEnvironment('API_BASE_URL');
  static const String apiKey = String.fromEnvironment('API_KEY');
}
