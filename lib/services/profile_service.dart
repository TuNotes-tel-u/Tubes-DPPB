import '../models/profile_model.dart';
import 'api_client.dart';

// CRUD Profile (/profiles)
class ProfileService {
  // READ ALL: GET /profiles, isinya hanya profil milik user yang login
  static Future<List<ProfileModel>> getAll() async {
    final json = await ApiClient.get('/profiles');
    final List items = json['data'] ?? [];
    return items.map((item) => ProfileModel.fromJson(item)).toList();
  }

  // READ DETAIL: GET /profiles/{id}
  static Future<ProfileModel> getById(int id) async {
    final json = await ApiClient.get('/profiles/$id');
    return ProfileModel.fromJson(json['data']);
  }

  // CREATE: POST /profiles
  static Future<ProfileModel> create(ProfileModel profile) async {
    final json = await ApiClient.post('/profiles', profile.toJson());
    return ProfileModel.fromJson(json['data']);
  }

  // UPDATE: PUT /profiles/{id}
  static Future<ProfileModel> update(int id, ProfileModel profile) async {
    final json = await ApiClient.put('/profiles/$id', profile.toJson());
    return ProfileModel.fromJson(json['data']);
  }

  // DELETE: DELETE /profiles/{id}
  static Future<void> delete(int id) => ApiClient.delete('/profiles/$id');
}
