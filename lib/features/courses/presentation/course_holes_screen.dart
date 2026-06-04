import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../application/course_repository_provider.dart';
import '../domain/golf_course.dart';

class CourseHolesScreen extends ConsumerWidget {
  const CourseHolesScreen({super.key, required this.courseId});

  final String courseId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final courseAsync = ref.watch(courseLayoutProvider(courseId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('홀 목록'),
      ),
      body: courseAsync.when(
        data: (course) {
          final holes = course.holes;

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: holes.length + 1,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              if (index == 0) {
                return _CourseHeader(course: course);
              }

              final hole = holes[index - 1];
              return _HoleCard(hole: hole);
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text('홀 데이터를 불러오지 못했습니다: $error'),
          ),
        ),
      ),
    );
  }
}

class _CourseHeader extends StatelessWidget {
  const _CourseHeader({required this.course});

  final GolfCourse course;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(course.name, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            Text('${course.location} · ${course.holeCount} holes'),
            const SizedBox(height: 8),
            Text('코스 섹션 ${course.sections.length}개 / 홀 ${course.holes.length}개'),
          ],
        ),
      ),
    );
  }
}

class _HoleCard extends StatelessWidget {
  const _HoleCard({required this.hole});

  final GolfHole hole;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Hole ${hole.holeNumber}',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                _InfoChip(label: 'Par ${hole.par}'),
                const SizedBox(width: 8),
                _InfoChip(label: 'Center ${hole.distanceMeters}m'),
              ],
            ),
            const SizedBox(height: 12),
            _CoordinateRow(
              label: 'Green center',
              target: hole.greenCenter,
              emptyText: '좌표 없음',
            ),
            const SizedBox(height: 6),
            _CoordinateRow(label: 'Green front', target: hole.greenFront),
            const SizedBox(height: 6),
            _CoordinateRow(label: 'Green back', target: hole.greenBack),
            if (hole.teePositions.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                'Tee: ${hole.teePositions.map((tee) => tee.label).join(', ')}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _CoordinateRow extends StatelessWidget {
  const _CoordinateRow({
    required this.label,
    required this.target,
    this.emptyText = '정보 없음',
  });

  final String label;
  final GreenTarget? target;
  final String emptyText;

  @override
  Widget build(BuildContext context) {
    final text = target == null
        ? emptyText
        : '${target!.location.latitude.toStringAsFixed(6)}, ${target!.location.longitude.toStringAsFixed(6)}';

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 96,
          child: Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
        ),
        Expanded(child: Text(text)),
      ],
    );
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.secondaryContainer,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        child: Text(label),
      ),
    );
  }
}
