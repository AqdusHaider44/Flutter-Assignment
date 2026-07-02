import 'dart:convert';
import 'package:http/http.dart' as http;

import '../models/course_model.dart';

/// Thrown when a [CourseApiService] request fails, carrying a
/// user-friendly message plus the original status code (if any) so the
/// controller/UI layer can react appropriately without knowing about
/// `http` package internals.
class CourseApiException implements Exception {
  final String message;
  final int? statusCode;

  CourseApiException(this.message, {this.statusCode});

  @override
  String toString() => message;
}

/// Service layer responsible for all REST API communication with
/// JSONPlaceholder (https://jsonplaceholder.typicode.com/guide).
///
/// This class contains ONLY networking/API logic — no Flutter widgets,
/// no state management, no navigation. It is consumed exclusively by
/// [CourseController], keeping API concerns fully separate from the UI,
/// per the assignment's architecture requirement.
///
/// Endpoints used (see the official guide for full behavior details):
///   GET    /posts        -> fetch course list
///   POST   /posts        -> create a course
///   PUT    /posts/:id    -> update a course
///   DELETE /posts/:id    -> delete a course
///
/// Note: JSONPlaceholder is a fake/mock API. POST/PUT/DELETE requests
/// are accepted and return a realistic response, but nothing is actually
/// persisted server-side — a fresh GET will not reflect prior writes.
/// This is documented behavior of the API, not a bug in this service.
class CourseApiService {
  CourseApiService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;
  static const String _baseUrl = 'https://jsonplaceholder.typicode.com';

  // JSONPlaceholder's /posts collection has 100 seeded items; we cap how
  // many we request so the "course list" stays a manageable size for a
  // mobile UI demo.
  static const int _courseLimit = 12;

  Map<String, String> get _jsonHeaders => {
        'Content-Type': 'application/json; charset=UTF-8',
      };

  /// GET /posts — fetches the list of courses.
  Future<List<Course>> fetchCourses() async {
    final uri = Uri.parse('$_baseUrl/posts').replace(queryParameters: {
      '_limit': '$_courseLimit',
    });

    try {
      final response = await _client.get(uri).timeout(
            const Duration(seconds: 15),
          );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body) as List<dynamic>;
        return data
            .map((item) => Course.fromJson(item as Map<String, dynamic>))
            .toList();
      }
      throw CourseApiException(
        'Failed to load courses (status ${response.statusCode})',
        statusCode: response.statusCode,
      );
    } on CourseApiException {
      rethrow;
    } catch (e) {
      throw CourseApiException('Could not fetch courses: ${e.toString()}');
    }
  }

  /// POST /posts — creates a new course.
  /// Returns the created [Course] as echoed back by the API (JSONPlaceholder
  /// assigns it a new `id`, typically 101).
  Future<Course> createCourse(Course course) async {
    final uri = Uri.parse('$_baseUrl/posts');

    try {
      final response = await _client
          .post(uri, headers: _jsonHeaders, body: jsonEncode(course.toJson()))
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 201 || response.statusCode == 200) {
        final json = jsonDecode(response.body) as Map<String, dynamic>;
        return Course.fromJson(json);
      }
      throw CourseApiException(
        'Failed to create course (status ${response.statusCode})',
        statusCode: response.statusCode,
      );
    } on CourseApiException {
      rethrow;
    } catch (e) {
      throw CourseApiException('Could not create course: ${e.toString()}');
    }
  }

  /// PUT /posts/:id — updates an existing course.
  Future<Course> updateCourse(Course course) async {
    if (course.id == null) {
      throw CourseApiException('Cannot update a course without an id');
    }
    final uri = Uri.parse('$_baseUrl/posts/${course.id}');

    try {
      final response = await _client
          .put(uri, headers: _jsonHeaders, body: jsonEncode(course.toJson()))
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body) as Map<String, dynamic>;
        // JSONPlaceholder's PUT response already includes the id, but we
        // fall back to the original in case the mock ever omits it.
        return Course.fromJson({'id': course.id, ...json});
      }
      throw CourseApiException(
        'Failed to update course (status ${response.statusCode})',
        statusCode: response.statusCode,
      );
    } on CourseApiException {
      rethrow;
    } catch (e) {
      throw CourseApiException('Could not update course: ${e.toString()}');
    }
  }

  /// DELETE /posts/:id — deletes a course.
  Future<void> deleteCourse(int id) async {
    final uri = Uri.parse('$_baseUrl/posts/$id');

    try {
      final response =
          await _client.delete(uri).timeout(const Duration(seconds: 15));

      if (response.statusCode != 200) {
        throw CourseApiException(
          'Failed to delete course (status ${response.statusCode})',
          statusCode: response.statusCode,
        );
      }
    } on CourseApiException {
      rethrow;
    } catch (e) {
      throw CourseApiException('Could not delete course: ${e.toString()}');
    }
  }

  void dispose() => _client.close();
}
