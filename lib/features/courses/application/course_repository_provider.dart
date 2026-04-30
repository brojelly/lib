import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/course_repository.dart';
import '../domain/golf_course.dart';

final courseRepositoryProvider = Provider<CourseRepository>((ref) {
  return CourseRepository();
});

final coursesProvider = FutureProvider<List<GolfCourse>>((ref) {
  return ref.watch(courseRepositoryProvider).fetchCourses();
});
