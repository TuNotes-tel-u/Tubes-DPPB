import '../models/tunotes_models.dart';
import 'api_client.dart';

/// CRUD 2: catatan dan tugas di dalam satu mata kuliah
/// (/study-list/{courseId}/entries).
class CourseEntryService {
  // GET /study-list/{courseId}/entries?type=note|homework
  static Future<List<CourseEntry>> fetchEntries(
    int courseId, {
    required bool isHomework,
  }) async {
    final response = await ApiClient.get(
      '/study-list/$courseId/entries',
      query: {'type': isHomework ? 'homework' : 'note'},
    ) as List;
    return response
        .map((json) => CourseEntry.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  // POST /study-list/{courseId}/entries
  static Future<CourseEntry> addEntry(int courseId, CourseEntry entry) async {
    final response = await ApiClient.post(
      '/study-list/$courseId/entries',
      entry.toJson(),
    );
    return CourseEntry.fromJson(response as Map<String, dynamic>);
  }

  // PUT /study-list/{courseId}/entries/{id}
  static Future<CourseEntry> updateEntry(
    int courseId,
    CourseEntry entry,
  ) async {
    final response = await ApiClient.put(
      '/study-list/$courseId/entries/${entry.id}',
      entry.toJson(),
    );
    return CourseEntry.fromJson(response as Map<String, dynamic>);
  }

  // PATCH /study-list/{courseId}/entries/{id} (hanya status selesai)
  static Future<CourseEntry> setDone(
    int courseId,
    int entryId,
    bool isDone,
  ) async {
    final response = await ApiClient.patch(
      '/study-list/$courseId/entries/$entryId',
      {'is_done': isDone},
    );
    return CourseEntry.fromJson(response as Map<String, dynamic>);
  }

  // DELETE /study-list/{courseId}/entries/{id}
  static Future<void> deleteEntry(int courseId, int entryId) =>
      ApiClient.delete('/study-list/$courseId/entries/$entryId');
}
