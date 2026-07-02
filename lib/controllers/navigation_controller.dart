import 'package:flutter/material.dart';

import '../models/subject_model.dart';
import '../models/user_model.dart';
import '../screens/course_list_screen.dart';
import '../screens/dashboard_screen.dart';
import '../screens/detail_screen.dart';
import '../screens/login_screen.dart';
import '../screens/registration_screen.dart';

/// Centralizes all navigation-related logic so screens don't need to
/// know about route construction or argument passing directly. This
/// keeps UI widgets focused purely on presentation.
class NavigationController {
  NavigationController._();

  static void toLogin(BuildContext context, {bool replace = true}) {
    final route = MaterialPageRoute(builder: (_) => const LoginScreen());
    if (replace) {
      Navigator.of(context).pushAndRemoveUntil(route, (r) => false);
    } else {
      Navigator.of(context).push(route);
    }
  }

  static void toRegistration(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const RegistrationScreen()),
    );
  }

  static void toDashboard(BuildContext context, UserModel user) {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => DashboardScreen(user: user)),
      (r) => false,
    );
  }

  static void toDetail(BuildContext context, SubjectModel subject) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => DetailScreen(subject: subject)),
    );
  }

  static void toCourseList(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const CourseListScreen()),
    );
  }
}
