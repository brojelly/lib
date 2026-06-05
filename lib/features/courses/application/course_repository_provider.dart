import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../data/course_repository.dart';
import '../domain/golf_course.dart';

final courseRepositoryProvider = Provider<CourseRepository>((ref) {
  return CourseRepository(Supabase.instance.client);
});

final coursesProvider = FutureProvider<List<GolfCourse>>((ref) {
  return ref.watch(courseRepositoryProvider).fetchCourses();
});

final courseLayoutProvider = FutureProvider.family<GolfCourse, String>((ref, courseId) {
  return ref.watch(courseRepositoryProvider).fetchCourseLayout(courseId);
});
