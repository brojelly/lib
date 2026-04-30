import '../domain/golf_course.dart';

class CourseRepository {
  Future<List<GolfCourse>> fetchCourses() async {
    return const [
      GolfCourse(
        id: 'south-club',
        name: 'South Club',
        location: 'Jeju',
        holeCount: 18,
      ),
      GolfCourse(
        id: 'river-hills',
        name: 'River Hills',
        location: 'Yeoju',
        holeCount: 18,
      ),
      GolfCourse(
        id: 'pine-valley',
        name: 'Pine Valley',
        location: 'Gapyeong',
        holeCount: 18,
      ),
    ];
  }
}
