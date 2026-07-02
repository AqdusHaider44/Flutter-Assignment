import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'services/local_storage_service.dart';
import 'services/course_api_service.dart';
import 'repositories/course_repository.dart';
import 'controllers/course_controller.dart';
import 'screens/course_list_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  final localService = LocalStorageService();
  await localService.init();

  final apiService = CourseApiService();
  final repository = CourseRepository(apiService, localService);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => CourseController(repository)..loadCourses()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Student Portal',
      home: const CourseListScreen(),
    );
  }
}