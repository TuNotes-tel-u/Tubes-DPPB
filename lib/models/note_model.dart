class Note {
  final int id;
  final int userId;
  final int? courseId;
  String? title; // nullable: fallback ke fileName kalau kosong
  String courseName;
  String? lecturerName;
  String? category;
  List<String> tags;
  String? description;
  String filePath;
  String fileName;
  int fileSize; // bytes
  String fileType; // pdf/doc/docx/txt/ppt/pptx/xlsx
  int? pageCount;
  bool isPublic;
  int downloadsCount;
  int viewCount;
  double avgRating;
  int ratingCount;
  String status; // 'active' | 'deleted'
  final DateTime createdAt;
  DateTime updatedAt;
  bool isFavorite;

  Note({
    required this.id,
    required this.userId,
    this.courseId,
    this.title,
    required this.courseName,
    this.lecturerName,
    this.category,
    this.tags = const [],
    this.description,
    required this.filePath,
    required this.fileName,
    required this.fileSize,
    required this.fileType,
    this.pageCount,
    this.isPublic = true,
    this.downloadsCount = 0,
    this.viewCount = 0,
    this.avgRating = 0.0,
    this.ratingCount = 0,
    this.status = 'active',
    required this.createdAt,
    required this.updatedAt,
    this.isFavorite = false,
  });

  // Fallback ke fileName jika title kosong/null sesuai spesifikasi kolom SQL
  String get displayTitle =>
      (title != null && title!.trim().isNotEmpty) ? title!.trim() : fileName;

  String get displayCategory =>
      (category != null && category!.trim().isNotEmpty)
          ? category!.trim()
          : 'Umum';

  String get formattedFileSize {
    final mb = fileSize / (1024 * 1024);
    if (mb >= 1.0) {
      return '${mb.toStringAsFixed(1)} MB';
    }
    final kb = (fileSize / 1024).round();
    return '$kb KB';
  }

  String get formattedDate {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${months[createdAt.month - 1]} ${createdAt.day}, ${createdAt.year}';
  }

  String get fullFormattedDate {
    const months = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December'
    ];
    return '${months[createdAt.month - 1]} ${createdAt.day}, ${createdAt.year}';
  }
}