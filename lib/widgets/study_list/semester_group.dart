import 'package:flutter/material.dart';
import '../../models/tunotes_models.dart';
import '../../theme/app_theme.dart';
import 'course_card.dart';

class SemesterGroup extends StatelessWidget {
  final String semesterName;
  final List<CourseItem> courses;
  final ValueChanged<CourseItem> onCourseTap;
  final VoidCallback onAddCourse;
  final ValueChanged<CourseItem>? onEditCourse;
  final ValueChanged<CourseItem>? onDeleteCourse;

  const SemesterGroup({
    super.key,
    required this.semesterName,
    required this.courses,
    required this.onCourseTap,
    required this.onAddCourse,
    this.onEditCourse,
    this.onDeleteCourse,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 16, bottom: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  semesterName,
                  style: textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: kTextPrimary,
                  ),
                ),
              ),
              Text(
                '${courses.length} mata kuliah',
                style: textTheme.bodySmall?.copyWith(
                  color: kTextSecondary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
        LayoutBuilder(
          builder: (context, constraints) {
            final int crossAxisCount = constraints.maxWidth >= 900
                ? 4
                : constraints.maxWidth >= 600
                    ? 3
                    : 2;

            return GridView.builder(
              physics: const NeverScrollableScrollPhysics(),
              shrinkWrap: true,
              padding: EdgeInsets.zero,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: crossAxisCount,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                mainAxisExtent: 268,
              ),
              itemCount: courses.length + 1,
              itemBuilder: (context, index) {
                if (index < courses.length) {
                  final course = courses[index];
                  return CourseCard(
                    course: course,
                    onTap: () => onCourseTap(course),
                    onEdit:
                        onEditCourse != null ? () => onEditCourse!(course) : null,
                    onDelete: onDeleteCourse != null
                        ? () => onDeleteCourse!(course)
                        : null,
                  );
                }
                return _AddCourseCard(onTap: onAddCourse);
              },
            );
          },
        ),
        const SizedBox(height: 8),
      ],
    );
  }
}

class _AddCourseCard extends StatelessWidget {
  final VoidCallback onTap;

  const _AddCourseCard({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: kSurface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: kBorder, width: 1),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: kPrimaryContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.add_rounded,
                color: kPrimary,
                size: 24,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'Tambah Mata Kuliah',
              style: textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
                color: kTextPrimary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4),
            Text(
              'Buat mata kuliah baru',
              style: textTheme.bodySmall?.copyWith(
                color: kTextSecondary,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
