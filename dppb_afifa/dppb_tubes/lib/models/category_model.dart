/// Kategori catatan yang tampil sebagai card pada halaman My Notes.
/// Satu kategori menampung banyak catatan (relasi one-to-many ke Note).
class NoteCategory {
  final int id;
  final String name;
  final String imagePath;
  final DateTime createdAt;
  final bool isSystem;

  const NoteCategory({
    required this.id,
    required this.name,
    required this.imagePath,
    required this.createdAt,
    this.isSystem = false,
  });

  String get formattedDate {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${months[createdAt.month - 1]} ${createdAt.day}, ${createdAt.year}';
  }
}
