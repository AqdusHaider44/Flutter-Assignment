import 'package:flutter/material.dart';
import '../models/course_model.dart';
import '../repositories/course_repository.dart';

class CourseController extends ChangeNotifier {
  final CourseRepository _repository;
  CourseController(this._repository);

  List<Course> _allCourses = [];
  List<Course> get courses => _allCourses;

  Future<void> loadCourses() async {
    _allCourses = await _repository.getCourses();
    notifyListeners();
  }

  Future<void> addCourse(Course course) async {
    final oldList = List<Course>.from(_allCourses);
    _allCourses.insert(0, course);
    notifyListeners();
    try {
      await _repository.createCourse(course);
    } catch (e) {
      _allCourses = oldList;
      notifyListeners();
      rethrow;
    }
  }
}