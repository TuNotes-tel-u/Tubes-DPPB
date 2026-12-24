import 'package:flutter/material.dart';
import '../models/tunotes_models.dart';
import '../theme/app_theme.dart';

class StudyListRepository {
  // Non-linear structure: Map<String, List<CourseItem>> grouped by semester
  static final Map<String, List<CourseItem>> coursesBySemester = {
    '2024 Fall': [
      CourseItem(
        id: '1',
        name: 'Kalkulus II',
        code: 'MAT201',
        sks: 3,
        semester: '2024 Fall',
        instructor: 'Dr. Ahmad Santoso',
        location: 'Ruang A-101, Gedung 1',
        startDate: 'September 1, 2024',
        link: 'https://course.example.com/calculus-ii',
        iconColor: kPrimary,
        iconData: Icons.functions_rounded,
        notes: [
          CourseNote(
            id: '1-1',
            title: 'Integral Tak Tentu',
            date: 'October 15, 2024',
          ),
          CourseNote(
            id: '1-2',
            title: 'Integral Tentu',
            date: 'October 20, 2024',
          ),
          CourseNote(
            id: '1-3',
            title: 'Aplikasi Integral',
            date: 'October 25, 2024',
          ),
        ],
      ),
      CourseItem(
        id: '2',
        name: 'Algoritma & Struktur Data',
        code: 'CS201',
        sks: 3,
        semester: '2024 Fall',
        instructor: 'Dr. Budi Raharjo',
        location: 'Ruang B-204, Gedung 2',
        startDate: 'September 3, 2024',
        link: 'https://course.example.com/algorithms',
        iconColor: kSuccess,
        iconData: Icons.memory_rounded,
        notes: [
          CourseNote(
            id: '2-1',
            title: 'Array & Linked List',
            date: 'October 10, 2024',
          ),
          CourseNote(
            id: '2-2',
            title: 'Stack & Queue',
            date: 'October 14, 2024',
          ),
        ],
      ),
      CourseItem(
        id: '3',
        name: 'Fisika Modern',
        code: 'PHY201',
        sks: 3,
        semester: '2024 Fall',
        instructor: 'Prof. Dr. Sarah Wijaya',
        location: 'Ruang C-301, Gedung 3',
        startDate: 'September 5, 2024',
        link: 'https://course.example.com/modern-physics',
        iconColor: kPurple,
        iconData: Icons.science_rounded,
        notes: [
          CourseNote(
            id: '3-1',
            title: 'Mekanika Kuantum Dasar',
            date: 'October 12, 2024',
          ),
        ],
      ),
    ],
    '2024 Spring': [
      CourseItem(
        id: '4',
        name: 'Basis Data',
        code: 'CS301',
        sks: 3,
        semester: '2024 Spring',
        instructor: 'Dr. Lisa Permata',
        location: 'Ruang A-204, Gedung 1',
        startDate: 'January 15, 2025',
        link: 'https://course.example.com/database',
        iconColor: kWarning,
        iconData: Icons.storage_rounded,
        notes: [
          CourseNote(
            id: '4-1',
            title: 'Relational Model',
            date: 'February 1, 2025',
          ),
          CourseNote(
            id: '4-2',
            title: 'SQL Advanced',
            date: 'February 8, 2025',
          ),
        ],
      ),
      CourseItem(
        id: '5',
        name: 'Jaringan Komputer',
        code: 'CS302',
        sks: 3,
        semester: '2024 Spring',
        instructor: 'Dr. Ahmad Santoso',
        location: 'Ruang B-301, Gedung 2',
        startDate: 'January 16, 2025',
        link: 'https://course.example.com/networking',
        iconColor: kPrimary,
        iconData: Icons.router_rounded,
        notes: [
          CourseNote(
            id: '5-1',
            title: 'OSI Model',
            date: 'February 3, 2025',
          ),
        ],
      ),
      CourseItem(
        id: '6',
        name: 'Machine Learning',
        code: 'CS401',
        sks: 3,
        semester: '2024 Spring',
        instructor: 'Prof. Dr. Sarah Wijaya',
        location: 'Ruang C-101, Gedung 3',
        startDate: 'January 17, 2025',
        link: 'https://course.example.com/ml',
        iconColor: kSuccess,
        iconData: Icons.psychology_rounded,
        notes: [
          CourseNote(
            id: '6-1',
            title: 'Supervised Learning',
            date: 'February 5, 2025',
          ),
        ],
      ),
    ],
  };

  static List<String> get semesterKeys => coursesBySemester.keys.toList();

  static int get totalCourses =>
      coursesBySemester.values.expand((c) => c).length;

  static int get totalNotes => coursesBySemester.values
      .expand((c) => c)
      .expand((c) => c.notes)
      .length;

  static int get activeSemesters => coursesBySemester.length;

  static void addSemester(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    coursesBySemester.putIfAbsent(trimmed, () => []);
  }

  static CourseItem? findCourseById(String id) {
    for (final list in coursesBySemester.values) {
      for (final course in list) {
        if (course.id == id) return course;
      }
    }
    return null;
  }

  static void addCourse(CourseItem course) {
    coursesBySemester.putIfAbsent(course.semester, () => []);
    coursesBySemester[course.semester]!.add(course);
  }

  static void updateCourse(CourseItem updated) {
    for (final entry in coursesBySemester.entries) {
      final idx = entry.value.indexWhere((c) => c.id == updated.id);
      if (idx != -1) {
        if (entry.key == updated.semester) {
          entry.value[idx] = updated;
        } else {
          entry.value.removeAt(idx);
          addCourse(updated);
        }
        return;
      }
    }
  }

  static void deleteCourse(CourseItem course) {
    coursesBySemester[course.semester]?.removeWhere((c) => c.id == course.id);
  }

  static void addNoteToCourse(String courseId, CourseNote note) {
    final course = findCourseById(courseId);
    if (course == null) return;
    updateCourse(course.copyWith(notes: [...course.notes, note]));
  }

  static void updateNoteInCourse(String courseId, CourseNote updatedNote) {
    final course = findCourseById(courseId);
    if (course == null) return;
    final updatedNotes = course.notes
        .map((n) => n.id == updatedNote.id ? updatedNote : n)
        .toList();
    updateCourse(course.copyWith(notes: updatedNotes));
  }

  static void deleteNoteFromCourse(String courseId, String noteId) {
    final course = findCourseById(courseId);
    if (course == null) return;
    final updatedNotes = course.notes.where((n) => n.id != noteId).toList();
    updateCourse(course.copyWith(notes: updatedNotes));
  }
}
