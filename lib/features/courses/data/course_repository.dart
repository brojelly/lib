import 'package:supabase_flutter/supabase_flutter.dart';

import '../domain/golf_course.dart';

class CourseRepository {
  CourseRepository(this._client);

  final SupabaseClient _client;

  Future<List<GolfCourse>> fetchCourses() async {
    try {
      final response = await _client
          .from('golf_courses')
          .select('id, name, location, hole_count')
          .order('name');

      final items = (response as List<dynamic>)
          .cast<Map<String, dynamic>>()
          .map(GolfCourse.fromMap)
          .toList();

      if (items.isNotEmpty) {
        return items;
      }
    } catch (_) {
      // Fallback handled below.
    }

    return _mockCourses;
  }

  Future<GolfCourse> fetchCourseLayout(String courseId) async {
    try {
      final courseResponse = await _client
          .from('golf_courses')
          .select('id, name, location, hole_count')
          .eq('id', courseId)
          .maybeSingle();

      if (courseResponse == null) {
        throw StateError('Course not found: $courseId');
      }

      final sectionsResponse = await _client
          .from('course_sections')
          .select('id, course_id, name, display_order')
          .eq('course_id', courseId)
          .order('display_order');

      final sectionMaps = (sectionsResponse as List<dynamic>)
          .cast<Map<String, dynamic>>();
      final sectionIds = sectionMaps.map((section) => section['id'].toString()).toList();

      final holeMaps = sectionIds.isEmpty
          ? <Map<String, dynamic>>[]
          : ((await _client
                      .from('holes')
                      .select(
                        'id, section_id, hole_number, par, distance_meters',
                      )
                      .inFilter('section_id', sectionIds)
                      .order('hole_number'))
                  as List<dynamic>)
              .cast<Map<String, dynamic>>();

      final holeIds = holeMaps.map((hole) => hole['id'].toString()).toList();

      final teeMaps = holeIds.isEmpty
          ? <Map<String, dynamic>>[]
          : ((await _client
                      .from('tee_positions')
                      .select(
                        'id, hole_id, label, latitude, longitude, display_order',
                      )
                      .inFilter('hole_id', holeIds)
                      .order('display_order'))
                  as List<dynamic>)
              .cast<Map<String, dynamic>>();

      final greenMaps = holeIds.isEmpty
          ? <Map<String, dynamic>>[]
          : ((await _client
                      .from('green_targets')
                      .select('id, hole_id, target_type, latitude, longitude')
                      .inFilter('hole_id', holeIds)) as List<dynamic>)
              .cast<Map<String, dynamic>>();

      final teesByHoleId = <String, List<TeePosition>>{};
      for (final teeMap in teeMaps) {
        final holeId = teeMap['hole_id'].toString();
        teesByHoleId.putIfAbsent(holeId, () => []).add(TeePosition.fromMap(teeMap));
      }

      final greensByHoleId = <String, Map<GreenTargetType, GreenTarget>>{};
      for (final greenMap in greenMaps) {
        final holeId = greenMap['hole_id'].toString();
        final target = GreenTarget.fromMap(greenMap);
        greensByHoleId.putIfAbsent(holeId, () => {})[target.type] = target;
      }

      final holesBySectionId = <String, List<GolfHole>>{};
      for (final holeMap in holeMaps) {
        final holeId = holeMap['id'].toString();
        final sectionId = holeMap['section_id'].toString();
        final greenTargets = greensByHoleId[holeId] ?? const {};

        final hole = GolfHole(
          id: holeId,
          holeNumber: (holeMap['hole_number'] as num).toInt(),
          par: (holeMap['par'] as num).toInt(),
          distanceMeters: (holeMap['distance_meters'] as num).toInt(),
          teePositions: teesByHoleId[holeId] ?? const [],
          greenFront: greenTargets[GreenTargetType.front],
          greenCenter: greenTargets[GreenTargetType.center],
          greenBack: greenTargets[GreenTargetType.back],
        );

        holesBySectionId.putIfAbsent(sectionId, () => []).add(hole);
      }

      final sections = sectionMaps
          .map((sectionMap) {
            final sectionHoles = List<GolfHole>.from(
              holesBySectionId[sectionMap['id'].toString()] ?? const <GolfHole>[],
            )..sort((a, b) => a.holeNumber.compareTo(b.holeNumber));

            return CourseSection(
              id: sectionMap['id'].toString(),
              name: sectionMap['name'] as String,
              displayOrder: (sectionMap['display_order'] as num?)?.toInt() ?? 0,
              holes: sectionHoles,
            );
          })
          .toList();

      return GolfCourse(
        id: courseResponse['id'].toString(),
        name: courseResponse['name'] as String,
        location: (courseResponse['location'] as String?) ?? '',
        holeCount: (courseResponse['hole_count'] as num?)?.toInt() ?? 0,
        sections: sections,
      );
    } catch (_) {
      for (final course in _mockCourses) {
        if (course.id == courseId) {
          return course;
        }
      }
      rethrow;
    }
  }
}

final _mockCourses = <GolfCourse>[
  GolfCourse(
    id: 'south-club',
    name: 'South Club',
    location: 'Jeju',
    holeCount: 18,
    sections: [
      CourseSection(
        id: 'south-club-out',
        name: 'OUT',
        displayOrder: 1,
        holes: List.generate(9, (index) {
          final holeNumber = index + 1;
          return GolfHole(
            id: 'south-out-$holeNumber',
            holeNumber: holeNumber,
            par: holeNumber % 3 == 0 ? 5 : 4,
            distanceMeters: 300 + (holeNumber * 12),
            teePositions: [
              TeePosition(
                id: 'south-out-$holeNumber-white',
                label: 'White',
                displayOrder: 1,
                location: GeoPoint(
                  latitude: 33.3700 + (holeNumber * 0.001),
                  longitude: 126.5300 + (holeNumber * 0.001),
                ),
              ),
            ],
            greenFront: GreenTarget(
              id: 'south-out-$holeNumber-front',
              type: GreenTargetType.front,
              location: GeoPoint(
                latitude: 33.3708 + (holeNumber * 0.001),
                longitude: 126.5308 + (holeNumber * 0.001),
              ),
            ),
            greenCenter: GreenTarget(
              id: 'south-out-$holeNumber-center',
              type: GreenTargetType.center,
              location: GeoPoint(
                latitude: 33.3710 + (holeNumber * 0.001),
                longitude: 126.5310 + (holeNumber * 0.001),
              ),
            ),
            greenBack: GreenTarget(
              id: 'south-out-$holeNumber-back',
              type: GreenTargetType.back,
              location: GeoPoint(
                latitude: 33.3712 + (holeNumber * 0.001),
                longitude: 126.5312 + (holeNumber * 0.001),
              ),
            ),
          );
        }),
      ),
      CourseSection(
        id: 'south-club-in',
        name: 'IN',
        displayOrder: 2,
        holes: List.generate(9, (index) {
          final holeNumber = index + 10;
          return GolfHole(
            id: 'south-in-$holeNumber',
            holeNumber: holeNumber,
            par: holeNumber % 4 == 0 ? 3 : 4,
            distanceMeters: 310 + (holeNumber * 10),
            teePositions: [
              TeePosition(
                id: 'south-in-$holeNumber-white',
                label: 'White',
                displayOrder: 1,
                location: GeoPoint(
                  latitude: 33.3800 + (holeNumber * 0.001),
                  longitude: 126.5400 + (holeNumber * 0.001),
                ),
              ),
            ],
            greenCenter: GreenTarget(
              id: 'south-in-$holeNumber-center',
              type: GreenTargetType.center,
              location: GeoPoint(
                latitude: 33.3810 + (holeNumber * 0.001),
                longitude: 126.5410 + (holeNumber * 0.001),
              ),
            ),
          );
        }),
      ),
    ],
  ),
  GolfCourse(
    id: 'river-hills',
    name: 'River Hills',
    location: 'Yeoju',
    holeCount: 18,
    sections: [
      CourseSection(
        id: 'river-hills-main',
        name: 'MAIN',
        displayOrder: 1,
        holes: List.generate(18, (index) {
          final holeNumber = index + 1;
          return GolfHole(
            id: 'river-$holeNumber',
            holeNumber: holeNumber,
            par: holeNumber == 4 || holeNumber == 16 ? 3 : 4,
            distanceMeters: 285 + (holeNumber * 11),
            greenCenter: GreenTarget(
              id: 'river-$holeNumber-center',
              type: GreenTargetType.center,
              location: GeoPoint(
                latitude: 37.2900 + (holeNumber * 0.001),
                longitude: 127.6300 + (holeNumber * 0.001),
              ),
            ),
          );
        }),
      ),
    ],
  ),
  GolfCourse(
    id: 'pine-valley',
    name: 'Pine Valley',
    location: 'Gapyeong',
    holeCount: 18,
    sections: [
      CourseSection(
        id: 'pine-valley-main',
        name: 'MAIN',
        displayOrder: 1,
        holes: List.generate(18, (index) {
          final holeNumber = index + 1;
          return GolfHole(
            id: 'pine-$holeNumber',
            holeNumber: holeNumber,
            par: holeNumber % 5 == 0 ? 5 : 4,
            distanceMeters: 295 + (holeNumber * 13),
            greenCenter: GreenTarget(
              id: 'pine-$holeNumber-center',
              type: GreenTargetType.center,
              location: GeoPoint(
                latitude: 37.8200 + (holeNumber * 0.001),
                longitude: 127.4700 + (holeNumber * 0.001),
              ),
            ),
          );
        }),
      ),
    ],
  ),
];
