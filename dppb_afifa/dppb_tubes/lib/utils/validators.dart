/// Validasi input yang dipakai bersama oleh form Login dan Register.
/// Dipisah di folder utils agar aturan validasi tidak duplikat antar screen.
class AppValidators {
  static const int minPasswordLength = 6;

  static final RegExp _emailPattern = RegExp(r'^[\w.+-]+@[\w-]+(\.[\w-]+)+$');

  static String? nameError(String value) {
    if (value.trim().isEmpty) {
      return 'Nama lengkap wajib diisi!';
    }
    return null;
  }

  static String? emailError(String value) {
    final email = value.trim();
    if (email.isEmpty) {
      return 'Email wajib diisi!';
    }
    if (!_emailPattern.hasMatch(email)) {
      return 'Format email tidak valid! Contoh: nama@kampus.ac.id';
    }
    return null;
  }

  static String? passwordError(String value) {
    if (value.isEmpty) {
      return 'Password wajib diisi!';
    }
    if (value.length < minPasswordLength) {
      return 'Password minimal $minPasswordLength karakter!';
    }
    return null;
  }
}
