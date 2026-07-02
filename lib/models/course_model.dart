import '../models/course_model.dart';
import '../services/course_api_service.dart';
import '../services/local_storage_service.dart';

class CourseRepository {
  final CourseApiService _apiService;
  final LocalStorageService _localService;

  CourseRepository(this._apiService, this._localService);

  Future<List<Course>> getCourses() async {
    try {
      final remoteCourses = await _apiService.fetchCourses();
      await _localService.cacheCourses(remoteCourses);
      return remoteCourses;
    } catch (e) {
      final localData = _localService.getCachedCourses();
      if (localData.isNotEmpty) return localData;
      rethrow;
    }
  }

  Future<void> createCourse(Course course) async => await _apiService.postCourse(course);
  Future<void> updateCourse(Course course) async => await _apiService.putCourse(course);
  Future<void> deleteCourse(String id) async => await _apiService.deleteCourse(id);
}