import 'package:flutter/foundation.dart';

import '../enums/request_state.dart';
import '../models/course_model.dart';
import '../services/course_api_service.dart';

/// Controller that owns all "Course" business logic for the CRUD feature.
///
/// Mirrors the pattern already used by `AuthController` /
/// `NavigationController` in this project: UI widgets never call
/// [CourseApiService] directly, and never contain networking code. They
/// only read [state] / [errorMessage] / [courses] and call the public
/// methods below, then rebuild via a `ListenableBuilder` (or similar)
/// since this extends [ChangeNotifier].
class CourseController extends ChangeNotifier {
  CourseController({CourseApiService? apiService})
      : _apiService = apiService ?? CourseApiService();

  final CourseApiService _apiService;

  RequestState _state = RequestState.idle;
  String? _errorMessage;
  List<Course> _courses = [];

  // Tracks in-flight per-item actions (update/delete) so the list UI can
  // show a small inline spinner on just the affected row instead of
  // blocking the whole screen.
  final Set<int> _mutatingCourseIds = {};

  RequestState get state => _state;
  String? get errorMessage => _errorMessage;
  List<Course> get courses => List.unmodifiable(_courses);
  bool isMutating(int? id) => id != null && _mutatingCourseIds.contains(id);

  /// GET — loads the course list. Sets [state] to loading, then
  /// success/error depending on the outcome.
  Future<void> loadCourses() async {
    _state = RequestState.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _apiService.fetchCourses();
      _courses = result;
      _state = RequestState.success;
    } on CourseApiException catch (e) {
      _state = RequestState.error;
      _errorMessage = e.message;
    } catch (e) {
      _state = RequestState.error;
      _errorMessage = 'Something went wrong while loading courses';
    }
    notifyListeners();
  }

  /// POST — creates a course and, on success, prepends it to the local
  /// list so the UI updates immediately without a full re-fetch (needed
  /// because JSONPlaceholder doesn't actually persist writes).
  Future<bool> addCourse({
    required String title,
    required String description,
    int instructorId = 1,
  }) async {
    _errorMessage = null;
    notifyListeners();

    try {
      final created = await _apiService.createCourse(
        Course(
          instructorId: instructorId,
          title: title,
          description: description,
        ),
      );
      // JSONPlaceholder always echoes id 101 for new posts; disambiguate
      // locally so multiple additions in one session don't collide.
      final localId = created.id ?? (_nextLocalId());
      _courses = [created.copyWith(id: localId), ..._courses];
      notifyListeners();
      return true;
    } on CourseApiException catch (e) {
      _errorMessage = e.message;
      notifyListeners();
      return false;
    } catch (e) {
      _errorMessage = 'Something went wrong while adding the course';
      notifyListeners();
      return false;
    }
  }

  int _nextLocalId() {
    final maxId = _courses.fold<int>(
        100, (max, c) => (c.id ?? 0) > max ? (c.id ?? 0) : max);
    return maxId + 1;
  }

  /// PUT — updates a course and, on success, replaces it in the local list.
  Future<bool> updateCourse(Course course) async {
    if (course.id == null) return false;
    _errorMessage = null;
    _mutatingCourseIds.add(course.id!);
    notifyListeners();

    try {
      final updated = await _apiService.updateCourse(course);
      _courses = _courses
          .map((c) => c.id == course.id ? updated.copyWith(id: course.id) : c)
          .toList();
      return true;
    } on CourseApiException catch (e) {
      _errorMessage = e.message;
      return false;
    } catch (e) {
      _errorMessage = 'Something went wrong while updating the course';
      return false;
    } finally {
      _mutatingCourseIds.remove(course.id);
      notifyListeners();
    }
  }

  /// DELETE — deletes a course and, on success, removes it from the
  /// local list.
  Future<bool> deleteCourse(int id) async {
    _errorMessage = null;
    _mutatingCourseIds.add(id);
    notifyListeners();

    try {
      await _apiService.deleteCourse(id);
      _courses = _courses.where((c) => c.id != id).toList();
      return true;
    } on CourseApiException catch (e) {
      _errorMessage = e.message;
      return false;
    } catch (e) {
      _errorMessage = 'Something went wrong while deleting the course';
      return false;
    } finally {
      _mutatingCourseIds.remove(id);
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _apiService.dispose();
    super.dispose();
  }
}
