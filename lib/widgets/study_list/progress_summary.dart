import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';

class ProgressSummary extends StatelessWidget {
  final int totalCourses;
  final int completedCourses;
  final int activeSemesters;

  const ProgressSummary({
    super.key,
    required this.totalCourses,
    required this.completedCourses,
    required this.activeSemesters,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Ringkasan Study Progress',
            style: textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w700,
              color: kTextPrimary,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _ProgressBox(
                  backgroundColor: const Color(0xFFEFF6FF),
                  iconColor: kPrimary,
                  iconData: Icons.menu_book_rounded,
                  number: totalCourses.toString(),
                  label: 'Mata Kuliah',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _ProgressBox(
                  backgroundColor: const Color(0xFFECFDF5),
                  iconColor: kSuccess,
                  iconData: Icons.check_circle_rounded,
                  number: completedCourses.toString(),
                  label: 'Selesai',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _ProgressBox(
                  backgroundColor: const Color(0xFFF5F3FF),
                  iconColor: kPurple,
                  iconData: Icons.calendar_month_rounded,
                  number: activeSemesters.toString(),
                  label: 'Semester',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ProgressBox extends StatelessWidget {
  final Color backgroundColor;
  final Color iconColor;
  final IconData iconData;
  final String number;
  final String label;

  const _ProgressBox({
    required this.backgroundColor,
    required this.iconColor,
    required this.iconData,
    required this.number,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              iconData,
              color: iconColor,
              size: 20,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            number,
            style: TextStyle(
              fontWeight: FontWeight.w800,
              color: iconColor,
              fontSize: 22,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontWeight: FontWeight.w500,
              color: kTextSecondary,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
