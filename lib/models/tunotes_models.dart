import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../utils/date_format_id.dart';

/// Semester milik pengguna (GET /semesters).
class Semester {
  final int id;
  final String name;

  const Semester({required this.id, required this.name});

  factory Semester.fromJson(Map<String, dynamic> json) =>
      Semester(id: json['id'] as int, name: json['nama'] as String);
}

/// Mata kuliah pada Study List (/study-list).
class CourseItem {
  /// Null selama data belum disimpan ke server.
  final int? id;
  final int? semesterId;
  final String name;
  final String code;
  final int sks;
  final String instructor;
  final String location;
  final DateTime? startDate;
  final String link;
  final bool isCompleted;

  const CourseItem({
    this.id,
    required this.semesterId,
    required this.name,
    required this.code,
    required this.sks,
    this.instructor = '',
    this.location = '',
    this.startDate,
    this.link = '',
    this.isCompleted = false,
  });

  factory CourseItem.fromJson(Map<String, dynamic> json) => CourseItem(
    id: json['id'] as int,
    semesterId: json['semester_id'] as int?,
    name: json['name'] as String,
    code: json['code'] as String? ?? '-',
    sks: json['sks'] as int? ?? 0,
    instructor: json['lecturer_name'] as String? ?? '',
    location: json['location'] as String? ?? '',
    startDate: DateTime.tryParse(json['start_date'] as String? ?? ''),
    link: json['link'] as String? ?? '',
    isCompleted: json['status'] == 'completed',
  );

  /// Field opsional yang kosong dikirim null supaya nilainya ikut terhapus.
  Map<String, dynamic> toJson() => {
    'semester_id': semesterId,
    'name': name,
    'code': code,
    'sks': sks,
    'lecturer_name': instructor.isEmpty ? null : instructor,
    'location': location.isEmpty ? null : location,
    'start_date': startDate == null ? null : toApiDate(startDate!),
    'link': link.isEmpty ? null : link,
    'status': isCompleted ? 'completed' : 'active',
  };

  // Ikon dan warna tidak disimpan di server, jadi diambil dari id.
  static const _icons = [
    Icons.menu_book_rounded,
    Icons.functions_rounded,
    Icons.memory_rounded,
    Icons.science_rounded,
    Icons.storage_rounded,
    Icons.code_rounded,
  ];
  static const _colors = [kPrimary, kSuccess, kWarning, kPurple, kError];

  IconData get iconData => _icons[(id ?? 0) % _icons.length];
  Color get iconColor => _colors[(id ?? 0) % _colors.length];
}

/// Catatan atau tugas di dalam mata kuliah (/study-list/{id}/entries).
class CourseEntry {
  final int? id;
  final String title;
  final String content;

  /// Catatan: tanggal catatan. Tugas: tenggat waktu.
  final DateTime date;
  final bool isHomework;
  final bool isDone;

  const CourseEntry({
    this.id,
    required this.title,
    this.content = '',
    required this.date,
    required this.isHomework,
    this.isDone = false,
  });

  factory CourseEntry.fromJson(Map<String, dynamic> json) => CourseEntry(
    id: json['id'] as int,
    title: json['title'] as String,
    content: json['content'] as String? ?? '',
    date: DateTime.parse(json['entry_date'] as String),
    isHomework: json['type'] == 'homework',
    isDone: json['is_done'] as bool? ?? false,
  );

  Map<String, dynamic> toJson() => {
    'type': isHomework ? 'homework' : 'note',
    'title': title,
    'content': content.isEmpty ? null : content,
    'entry_date': toApiDate(date),
    'is_done': isDone,
  };
}

/// Data yang dikirim ke halaman form mata kuliah.
class CourseFormArgs {
  final List<Semester> semesters;
  final int? semesterId;

  /// Null berarti tambah, terisi berarti edit.
  final CourseItem? course;

  const CourseFormArgs({required this.semesters, this.semesterId, this.course});
}

/// Data yang dikirim ke halaman form catatan/tugas.
class EntryFormArgs {
  final int courseId;
  final bool isHomework;
  final CourseEntry? entry;

  const EntryFormArgs({
    required this.courseId,
    required this.isHomework,
    this.entry,
  });
}

/// Data yang dikirim ke halaman detail catatan/tugas.
class EntryDetailArgs {
  final CourseItem course;
  final CourseEntry entry;

  const EntryDetailArgs({required this.course, required this.entry});
}
