import 'package:flutter/material.dart';

/// Data model representing a single subject/course shown on the
/// Dashboard Screen and passed forward to the Detail Screen.
class SubjectModel {
  final String name;
  final String description;
  final String schedule;
  final IconData icon;
  final Color color;

  const SubjectModel({
    required this.name,
    required this.description,
    required this.schedule,
    required this.icon,
    required this.color,
  });
}

/// Static list of subjects used for the Dashboard Screen.
/// In a real app this would come from an API / database.
class SubjectRepository {
  static List<SubjectModel> getSubjects() {
    return [
      const SubjectModel(
        name: 'Mobile App Development',
        description:
            'Covers native and cross-platform mobile app development using '
            'Flutter, focusing on widgets, state management, navigation, '
            'and publishing apps to app stores. Students build real-world '
            'projects to master UI/UX and app architecture principles.',
        schedule: 'Mon & Wed, 10:00 AM - 11:30 AM, Room 204',
        icon: Icons.phone_android,
        color: Color(0xFF4C6FFF),
      ),
      const SubjectModel(
        name: 'Software Re-engineering',
        description:
            'Explores techniques for analyzing, restructuring, and '
            'modernizing legacy software systems. Topics include reverse '
            'engineering, refactoring, migration strategies, and '
            'maintaining large-scale codebases.',
        schedule: 'Tue & Thu, 1:00 PM - 2:30 PM, Room 118',
        icon: Icons.build_circle,
        color: Color(0xFFFF6B6B),
      ),
      const SubjectModel(
        name: 'Management Information Systems (MIS)',
        description:
            'Introduces the role of information systems in organizations, '
            'covering enterprise systems, decision support, dashboards, '
            'and how businesses use data to drive strategic decisions.',
        schedule: 'Mon & Fri, 3:00 PM - 4:30 PM, Room 301',
        icon: Icons.dashboard_customize,
        color: Color(0xFF34C759),
      ),
    ];
  }
}
