import 'package:hive_flutter/hive_flutter.dart';
import '../models/course_model.dart';

class LocalStorageService {
  static const String _courseBoxName = 'courses_box';
  
  Future<void> init() async {
    await Hive.initFlutter();
    await Hive.openBox(_courseBoxName);
  }

  Future<void> cacheCourses(List<Course> courses) async {
    final box = Hive.box(_courseBoxName);
    // Assuming Course model has a toJson method
    final data = courses.map((e) => e.toJson()).toList();
    await box.put('cached_list', data);
  }

  List<Course> getCachedCourses() {
    final box = Hive.box(_courseBoxName);
    final dynamic cached = box.get('cached_list');
    if (cached == null) return [];
    
    return (cached as List).map((e) => Course.fromJson(Map<String, dynamic>.from(e))).toList();
  }
}