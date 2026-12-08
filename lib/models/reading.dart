class Reading {
  int id;
  int? noteId;
  String noteTitle;
  String category;
  String course;
  String lecturer;
  String fileType;
  String description;
  List<String> tags;
  String status;
  int progress;
  DateTime? targetDate;
  final DateTime addedAt;

  Reading({
    required this.id,
    this.noteId,
    required this.noteTitle,
    this.category = 'Umum',
    this.course = 'Umum',
    this.lecturer = 'Dosen Pengampu',
    this.fileType = 'pdf',
    this.description = '',
    this.tags = const [],
    required this.status,
    required this.progress,
    this.targetDate,
    DateTime? addedAt,
  }) : addedAt = addedAt ?? DateTime.now();
}
