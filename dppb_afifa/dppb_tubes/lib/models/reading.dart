// Syarat PDF (Nilai Tambah - Parsing Model):
// Mengubah data JSON dari API /api/v1/readings menjadi objek Dart (fromJson),
// dan menyiapkan body untuk POST/PUT ke API (toJson).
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

  // Mengubah response JSON dari backend Laravel menjadi objek Reading
  factory Reading.fromJson(Map<String, dynamic> json) {
    final rawDate = json['target_date']?.toString();
    return Reading(
      id: json['id'] ?? 0,
      noteTitle: json['note_title'] ?? '',
      status: json['status'] ?? 'Belum Dibaca',
      progress: json['progress'] ?? 0,
      targetDate: rawDate != null && rawDate.isNotEmpty
          ? DateTime.tryParse(rawDate)
          : null,
    );
  }

  // Mengubah objek Reading menjadi JSON untuk dikirim saat POST / PUT
  // Catatan: sesuai backend ReadingController.php, progress dihitung otomatis dari status
  Map<String, dynamic> toJson() {
    final date = targetDate ?? DateTime.now().add(const Duration(days: 7));
    final formattedDate =
        '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

    return {
      'note_title': noteTitle,
      'status': status,
      'target_date': formattedDate,
    };
  }
}
