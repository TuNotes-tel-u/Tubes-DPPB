import '../models/tunotes_models.dart';
import 'api_client.dart';

/// CRUD 1: mata kuliah pada Study List (/study-list) dan daftar semester.
class StudyListService {
  /// Jumlah mata kuliah terakhir yang dimuat, dipakai ringkasan di Profile.
  static int lastTotalCourses = 0;

  // GET /semesters
  static Future<List<Semester>> fetchSemesters() async {
    final response = await ApiClient.get('/semesters') as List;
    return response
        .map((json) => Semester.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  // POST /semesters
  static Future<Semester> addSemester(String name) async {
    final response = await ApiClient.post('/semesters', {'nama': name});
    return Semester.fromJson(response as Map<String, dynamic>);
  }

  // GET /study-list (semua halaman)
  static Future<List<CourseItem>> fetchCourses() async {
    final courses = <CourseItem>[];
    var page = 1;
    var lastPage = 1;
    do {
      final response = await ApiClient.get(
        '/study-list',
        query: {'per_page': '100', 'page': '$page'},
      );
      courses.addAll(
        (response['data'] as List).map(
          (json) => CourseItem.fromJson(json as Map<String, dynamic>),
        ),
      );
      lastPage = response['last_page'] as int;
      page++;
    } while (page <= lastPage);
    lastTotalCourses = courses.length;
    return courses;
  }

  // GET /study-list/{id}
  static Future<CourseItem> fetchCourse(int id) async {
    final response = await ApiClient.get('/study-list/$id');
    return CourseItem.fromJson(response as Map<String, dynamic>);
  }

  // POST /study-list
  static Future<CourseItem> addCourse(CourseItem course) async {
    final response = await ApiClient.post('/study-list', course.toJson());
    return CourseItem.fromJson(response as Map<String, dynamic>);
  }

  // PUT /study-list/{id}
  static Future<CourseItem> updateCourse(CourseItem course) async {
    final response = await ApiClient.put(
      '/study-list/${course.id}',
      course.toJson(),
    );
    return CourseItem.fromJson(response as Map<String, dynamic>);
  }

  // DELETE /study-list/{id}
  static Future<void> deleteCourse(int id) =>
      ApiClient.delete('/study-list/$id');
}
