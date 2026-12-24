import '../models/user_model.dart';
import '../utils/notes_repository.dart';
import 'api_client.dart';
import 'study_list_service.dart';
import 'token_storage.dart';

/// Login, register, dan logout lewat REST API.
class AuthService {
  // POST /login
  static Future<void> login(String email, String password) async {
    final response = await ApiClient.post('/login', {
      'email': email,
      'password': password,
      'device_name': 'flutter',
    }, withToken: false);
    await _saveSession(response['data'] as Map<String, dynamic>);
  }

  // POST /register
  static Future<void> register({
    required String name,
    required String email,
    required String password,
    String? username,
  }) async {
    await ApiClient.post('/register', {
      'name': name,
      'email': email,
      'password': password,
      'password_confirmation': password,
      'username': ?username,
    }, withToken: false);
  }

  /// Dipakai splash: true kalau token yang tersimpan masih berlaku.
  static Future<bool> restoreSession() async {
    if (await TokenStorage.accessToken() == null) return false;
    try {
      // GET /me
      final response = await ApiClient.get('/me');
      _setCurrentUser(response['data'] as Map<String, dynamic>);
      return true;
    } on ApiException catch (e) {
      if (e.isUnauthorized) await TokenStorage.clear();
      return false;
    }
  }

  // POST /logout
  static Future<void> logout() async {
    try {
      final refreshToken = await TokenStorage.refreshToken();
      await ApiClient.post('/logout', {'refresh_token': ?refreshToken});
    } on ApiException {
      // Token di perangkat tetap dihapus walaupun server tidak terjangkau.
    } finally {
      await TokenStorage.clear();
      StudyListService.lastTotalCourses = 0;
    }
  }

  static Future<void> _saveSession(Map<String, dynamic> data) async {
    await TokenStorage.save(
      accessToken: data['access_token'] as String,
      refreshToken: data['refresh_token'] as String,
    );
    _setCurrentUser(data['user'] as Map<String, dynamic>);
  }

  static void _setCurrentUser(Map<String, dynamic> user) {
    NotesRepository.currentUser = UserModel(
      id: user['id'] as int,
      name: user['name'] as String,
      email: user['email'] as String,
      password: '',
      username: user['username'] as String?,
    );
  }
}
