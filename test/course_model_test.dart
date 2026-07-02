import 'package:flutter_test/flutter_test.dart';
import 'package:student_portal_app/models/course_model.dart';

void main() {
  group('Course.fromJson / toJson', () {
    test('parses a JSONPlaceholder post correctly', () {
      final json = {
        'userId': 1,
        'id': 1,
        'title': 'Intro to Flutter',
        'body': 'Learn the fundamentals of building apps with Flutter.',
      };

      final course = Course.fromJson(json);

      expect(course.id, 1);
      expect(course.instructorId, 1);
      expect(course.title, 'Intro to Flutter');
      expect(course.description,
          'Learn the fundamentals of building apps with Flutter.');
    });

    test('serializes back into the /posts request shape', () {
      const course = Course(
        id: 5,
        instructorId: 2,
        title: 'Software Re-engineering',
        description: 'Covers legacy system modernization.',
      );

      final json = course.toJson();

      expect(json['id'], 5);
      expect(json['userId'], 2);
      expect(json['title'], 'Software Re-engineering');
      expect(json['body'], 'Covers legacy system modernization.');
    });

    test('copyWith overrides only the specified fields', () {
      const course = Course(
        id: 1,
        instructorId: 1,
        title: 'Original',
        description: 'Original description',
      );

      final updated = course.copyWith(title: 'Updated');

      expect(updated.title, 'Updated');
      expect(updated.description, 'Original description');
      expect(updated.id, 1);
    });
  });
}
