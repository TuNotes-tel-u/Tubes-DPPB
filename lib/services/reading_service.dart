import '../models/reading.dart';
import 'api_client.dart';

// CRUD Notes Read (/readings)
class ReadingService {
  // READ ALL: GET /readings, backend membaginya 10 data per halaman
  static Future<List<Reading>> getAll() async {
    final readings = <Reading>[];
    var page = 1;
    var lastPage = 1;
    do {
      final json = await ApiClient.get('/readings', query: {'page': '$page'});
      final List items = json['data'] ?? [];
      readings.addAll(items.map((item) => Reading.fromJson(item)));
      lastPage = json['last_page'] ?? 1;
      page++;
    } while (page <= lastPage);
    return readings;
  }

  // READ DETAIL: GET /readings/{id}
  static Future<Reading> getById(int id) async =>
      Reading.fromJson(await ApiClient.get('/readings/$id'));

  // CREATE: POST /readings
  static Future<Reading> create(Reading reading) async {
    final json = await ApiClient.post('/readings', reading.toJson());
    return Reading.fromJson(json['data']);
  }

  // UPDATE: PUT /readings/{id}
  static Future<Reading> update(int id, Reading reading) async {
    final json = await ApiClient.put('/readings/$id', reading.toJson());
    return Reading.fromJson(json['data']);
  }

  // DELETE: DELETE /readings/{id}
  static Future<void> delete(int id) => ApiClient.delete('/readings/$id');
}
