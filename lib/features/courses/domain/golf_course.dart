enum GreenTargetType { front, center, back }

class GeoPoint {
  const GeoPoint({
    required this.latitude,
    required this.longitude,
  });

  final double latitude;
  final double longitude;

  factory GeoPoint.fromMap(Map<String, dynamic> map) {
    return GeoPoint(
      latitude: (map['latitude'] as num).toDouble(),
      longitude: (map['longitude'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'latitude': latitude,
      'longitude': longitude,
    };
  }
}

class TeePosition {
  const TeePosition({
    required this.id,
    required this.label,
    required this.location,
    this.displayOrder,
  });

  final String id;
  final String label;
  final GeoPoint location;
  final int? displayOrder;

  factory TeePosition.fromMap(Map<String, dynamic> map) {
    return TeePosition(
      id: map['id'].toString(),
      label: map['label'] as String,
      displayOrder: (map['display_order'] as num?)?.toInt(),
      location: GeoPoint.fromMap(map),
    );
  }
}

class GreenTarget {
  const GreenTarget({
    required this.id,
    required this.type,
    required this.location,
  });

  final String id;
  final GreenTargetType type;
  final GeoPoint location;

  factory GreenTarget.fromMap(Map<String, dynamic> map) {
    return GreenTarget(
      id: map['id'].toString(),
      type: GreenTargetType.values.firstWhere(
        (value) => value.name == map['target_type'],
      ),
      location: GeoPoint.fromMap(map),
    );
  }
}

class GolfHole {
  const GolfHole({
    required this.id,
    required this.holeNumber,
    required this.par,
    required this.distanceMeters,
    this.teePositions = const [],
    this.greenFront,
    this.greenCenter,
    this.greenBack,
  });

  final String id;
  final int holeNumber;
  final int par;
  final int distanceMeters;
  final List<TeePosition> teePositions;
  final GreenTarget? greenFront;
  final GreenTarget? greenCenter;
  final GreenTarget? greenBack;
}

class CourseSection {
  const CourseSection({
    required this.id,
    required this.name,
    required this.displayOrder,
    this.holes = const [],
  });

  final String id;
  final String name;
  final int displayOrder;
  final List<GolfHole> holes;
}

class GolfCourse {
  const GolfCourse({
    required this.id,
    required this.name,
    required this.location,
    required this.holeCount,
    this.sections = const [],
  });

  final String id;
  final String name;
  final String location;
  final int holeCount;
  final List<CourseSection> sections;

  List<GolfHole> get holes {
    return sections
        .expand((section) => section.holes)
        .toList()
      ..sort((a, b) => a.holeNumber.compareTo(b.holeNumber));
  }

  factory GolfCourse.fromMap(Map<String, dynamic> map) {
    return GolfCourse(
      id: map['id'].toString(),
      name: map['name'] as String,
      location: (map['location'] as String?) ?? '',
      holeCount: (map['hole_count'] as num?)?.toInt() ?? 0,
    );
  }
}
