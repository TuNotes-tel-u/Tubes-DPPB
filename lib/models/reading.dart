class Reading {
  int id;
  String noteTitle;
  String category;
  String course;
  String status;
  int progress;
  DateTime? targetDate;

  Reading({
    required this.id,
    required this.noteTitle,
    this.category = 'Umum',
    this.course = 'Umum',
    required this.status,
    required this.progress,
    this.targetDate,
  });
}
