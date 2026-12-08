import 'package:flutter/material.dart';

/// Course item in Study List, containing nested list of CourseNote (non-linear structure).
class CourseItem {
  final String id;
  final String name;
  final String code;
  final int sks;
  final String semester;
  final String instructor;
  final String location;
  final String startDate;
  final String link;
  final Color iconColor;
  final IconData iconData;
  final List<CourseNote> notes;

  CourseItem({
    required this.id,
    required this.name,
    required this.code,
    required this.sks,
    required this.semester,
    required this.instructor,
    required this.location,
    required this.startDate,
    required this.link,
    required this.iconColor,
    required this.iconData,
    this.notes = const [],
  });

  int get notesCount => notes.length;

  CourseItem copyWith({
    String? id,
    String? name,
    String? code,
    int? sks,
    String? semester,
    String? instructor,
    String? location,
    String? startDate,
    String? link,
    Color? iconColor,
    IconData? iconData,
    List<CourseNote>? notes,
  }) {
    return CourseItem(
      id: id ?? this.id,
      name: name ?? this.name,
      code: code ?? this.code,
      sks: sks ?? this.sks,
      semester: semester ?? this.semester,
      instructor: instructor ?? this.instructor,
      location: location ?? this.location,
      startDate: startDate ?? this.startDate,
      link: link ?? this.link,
      iconColor: iconColor ?? this.iconColor,
      iconData: iconData ?? this.iconData,
      notes: notes ?? this.notes,
    );
  }
}

class CourseNote {
  final String id;
  final String title;
  final String date;
  final String? description;
  final bool isHomework;

  CourseNote({
    required this.id,
    required this.title,
    required this.date,
    this.description,
    this.isHomework = false,
  });

  CourseNote copyWith({
    String? id,
    String? title,
    String? date,
    String? description,
    bool? isHomework,
  }) {
    return CourseNote(
      id: id ?? this.id,
      title: title ?? this.title,
      date: date ?? this.date,
      description: description ?? this.description,
      isHomework: isHomework ?? this.isHomework,
    );
  }
}

enum FormMode { add, edit }

class FormArgs {
  final FormMode mode;
  final CourseItem? course;
  final CourseNote? note;
  final String? semesterKey;
  final bool isHomework;

  const FormArgs({
    required this.mode,
    this.course,
    this.note,
    this.semesterKey,
    this.isHomework = false,
  });
}
