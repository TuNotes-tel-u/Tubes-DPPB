import '../models/category_model.dart';
import '../models/note_model.dart';
import '../models/user_model.dart';

class NotesRepository {
  // User aktif & daftar user terdaftar di memori
  static UserModel currentUser = const UserModel(
    id: 1,
    name: 'Lani',
    email: 'lani@student.telkomuniversity.ac.id',
    password: '123456',
  );

  static final List<UserModel> registeredUsers = [
    currentUser,
  ];

  // Kategori default pada form Upload Notes (user tetap dapat menambah kategori baru)
  static final List<String> defaultCategories = [
    'TuNotes',
    'Discrete Mathematics',
    'Data Structures & Algorithms',
    'Organic Chemistry II',
    'Computer Science',
    'Financial Management',
  ];

  // Struktur data linear utama: List<Note> berdasarkan skema tabel SQL notes
  static final List<Note> notes = [
    Note(
      id: 1,
      userId: 1,
      courseId: 101,
      title: 'Kalkulus Integral dan Diferensial',
      courseName: 'Kalkulus Lanjut',
      lecturerName: 'Dr. Ahmad Santoso',
      category: 'Discrete Mathematics',
      tags: ['kalkulus', 'integral', 'matematika'],
      description: 'Rangkuman teknik integrasi dan persamaan diferensial dasar.',
      filePath: '/uploads/kalkulus_integral.pdf',
      fileName: 'kalkulus_integral.pdf',
      fileSize: 2411724,
      fileType: 'pdf',
      pageCount: 24,
      downloadsCount: 234,
      viewCount: 510,
      avgRating: 4.8,
      ratingCount: 42,
      createdAt: DateTime(2024, 4, 2),
      updatedAt: DateTime(2024, 4, 2),
      isFavorite: false,
    ),
    Note(
      id: 2,
      userId: 1,
      courseId: 102,
      title: 'Fisika Kuantum Dasar',
      courseName: 'Fisika Modern',
      lecturerName: 'Prof. Dr. Sarah Wijaya',
      category: 'Organic Chemistry II',
      tags: ['fisika', 'kuantum', 'sains'],
      description: 'Materi dualisme gelombang-partikel dan persamaan Schrodinger.',
      filePath: '/uploads/fisika_kuantum.pptx',
      fileName: 'fisika_kuantum.pptx',
      fileSize: 4508876,
      fileType: 'pptx',
      pageCount: 36,
      downloadsCount: 189,
      viewCount: 412,
      avgRating: 4.9,
      ratingCount: 38,
      createdAt: DateTime(2024, 8, 2),
      updatedAt: DateTime(2024, 8, 2),
      isFavorite: false,
    ),
    Note(
      id: 3,
      userId: 1,
      courseId: 103,
      title: 'Algoritma dan Struktur Data',
      courseName: 'Algoritma dan Struktur Data',
      lecturerName: 'Dr. Budi Raharjo',
      category: 'Data Structures & Algorithms',
      tags: ['sorting', 'tree', 'graph'],
      description:
          'Catatan lengkap tentang algoritma sorting yang mencakup bubble sort, insertion sort, selection sort, merge sort, dan quick sort.',
      filePath: '/uploads/algoritma-sorting.docx',
      fileName: 'algoritma-sorting.docx',
      fileSize: 1887436,
      fileType: 'docx',
      pageCount: 18,
      downloadsCount: 156,
      viewCount: 320,
      avgRating: 4.7,
      ratingCount: 29,
      createdAt: DateTime(2024, 7, 11),
      updatedAt: DateTime(2024, 7, 11),
      isFavorite: false,
    ),
    Note(
      id: 4,
      userId: 1,
      courseId: 104,
      title: 'Manajemen Keuangan',
      courseName: 'Manajemen Keuangan Perusahaan',
      lecturerName: 'Dr. Lisa Permata',
      category: 'Financial Management',
      tags: ['keuangan', 'investasi', 'neraca'],
      description: 'Analisis rasio keuangan, arus kas, dan perencanaan modal.',
      filePath: '/uploads/manajemen_keuangan.pdf',
      fileName: 'manajemen_keuangan.pdf',
      fileSize: 1572864,
      fileType: 'pdf',
      pageCount: 15,
      downloadsCount: 98,
      viewCount: 215,
      avgRating: 4.6,
      ratingCount: 19,
      createdAt: DateTime(2024, 6, 20),
      updatedAt: DateTime(2024, 6, 20),
      isFavorite: false,
    ),
    Note(
      id: 5,
      userId: 1,
      courseId: 101,
      title: 'Algoritma dan Struktur Data',
      courseName: 'Discrete Mathematics',
      lecturerName: 'Dr. Michael Johnson',
      category: 'Discrete Mathematics',
      tags: ['graf', 'logika', 'himpunan'],
      description: 'Tugas akhir logika proposisional dan teori graf.',
      filePath: '/uploads/calculus_assignment_final.pdf',
      fileName: 'calculus_assignment_final.pdf',
      fileSize: 2411724,
      fileType: 'pdf',
      pageCount: 12,
      downloadsCount: 112,
      viewCount: 240,
      avgRating: 4.8,
      ratingCount: 21,
      createdAt: DateTime(2024, 3, 15),
      updatedAt: DateTime(2024, 3, 15),
      isFavorite: false,
    ),
    Note(
      id: 6,
      userId: 1,
      courseId: 101,
      title: 'Physics Lab Report',
      courseName: 'Discrete Mathematics',
      lecturerName: 'Prof. Emily Davis',
      category: 'Discrete Mathematics',
      tags: ['lab', 'report'],
      description: 'Laporan praktikum pengukuran dan analisis ketidakpastian.',
      filePath: '/uploads/physics_lab_report.docx',
      fileName: 'physics_lab_report.docx',
      fileSize: 1258291,
      fileType: 'docx',
      pageCount: 10,
      downloadsCount: 84,
      viewCount: 175,
      avgRating: 4.7,
      ratingCount: 14,
      createdAt: DateTime(2024, 3, 12),
      updatedAt: DateTime(2024, 3, 12),
      isFavorite: false,
    ),
    Note(
      id: 7,
      userId: 1,
      courseId: 101,
      title: 'Statistics Data Analysis',
      courseName: 'Discrete Mathematics',
      lecturerName: 'Dr. Robert Wilson',
      category: 'Discrete Mathematics',
      tags: ['statistik', 'data', 'excel'],
      description: 'Pengolahan data statistik deskriptif dan inferensial.',
      filePath: '/uploads/statistics_analysis.xlsx',
      fileName: 'statistics_analysis.xlsx',
      fileSize: 943718,
      fileType: 'xlsx',
      pageCount: 8,
      downloadsCount: 95,
      viewCount: 198,
      avgRating: 4.9,
      ratingCount: 17,
      createdAt: DateTime(2024, 3, 10),
      updatedAt: DateTime(2024, 3, 10),
      isFavorite: false,
    ),
  ];

  // Gambar latar card kategori (aset desain My Notes dari tim UI)
  static const List<String> categoryImages = [
    'assets/images/categories/MyNotes1.jpg',
    'assets/images/categories/MyNotes2.jpg',
    'assets/images/categories/MyNotes3.jpg',
    'assets/images/categories/MyNotes4.jpg',
    'assets/images/categories/MyNotes5.jpg',
    'assets/images/categories/MyNotes6.jpg',
    'assets/images/categories/MyNotes7.jpg',
    'assets/images/categories/MyNotes8.jpg',
  ];

  // Kategori platform bawaan. Card kategori di My Notes dibangun dari list ini,
  // bukan dari catatan, sehingga kategori kosong tetap tampil.
  static const String systemCategoryName = 'TuNotes';

  static final List<NoteCategory> categories = _seedCategories();

  static List<NoteCategory> _seedCategories() {
    final list = <NoteCategory>[
      NoteCategory(
        id: 1,
        name: systemCategoryName,
        imagePath: categoryImages.first,
        createdAt: DateTime(2024, 1, 1),
        isSystem: true,
      ),
    ];

    final earliestByCategory = <String, DateTime>{};
    final categoryOrder = <String>[];
    for (final note in notes) {
      final name = note.displayCategory;
      if (!earliestByCategory.containsKey(name)) {
        earliestByCategory[name] = note.createdAt;
        categoryOrder.add(name);
      } else if (note.createdAt.isBefore(earliestByCategory[name]!)) {
        earliestByCategory[name] = note.createdAt;
      }
    }

    for (var i = 0; i < categoryOrder.length; i++) {
      final name = categoryOrder[i];
      list.add(
        NoteCategory(
          id: i + 2,
          name: name,
          imagePath: categoryImages[(i + 1) % categoryImages.length],
          createdAt: earliestByCategory[name]!,
        ),
      );
    }

    return list;
  }

  static NoteCategory? findCategory(String name) {
    final normalized = name.trim().toLowerCase();
    for (final category in categories) {
      if (category.name.trim().toLowerCase() == normalized) return category;
    }
    return null;
  }

  /// Menambah kategori baru dari form pop-up My Notes.
  /// Nama yang sama (tanpa membedakan huruf besar/kecil) mengembalikan kategori lama.
  static NoteCategory addCategory(String name) {
    final trimmed = name.trim();
    final existing = findCategory(trimmed);
    if (existing != null) return existing;

    final now = DateTime.now();
    final category = NoteCategory(
      id: now.millisecondsSinceEpoch,
      name: trimmed,
      imagePath: categoryImages[categories.length % categoryImages.length],
      createdAt: now,
    );
    // Disimpan tepat di bawah kategori bawaan TuNotes.
    categories.insert(1, category);
    return category;
  }

  /// Semua catatan aktif yang dikelompokkan dalam satu kategori.
  static List<Note> notesInCategory(String name) {
    final normalized = name.trim().toLowerCase();
    return notes
        .where(
          (n) =>
              n.status == 'active' &&
              n.displayCategory.toLowerCase() == normalized,
        )
        .toList();
  }

  // Struktur data non-linear: Map<String, List<Note>> untuk pengelompokan per kategori
  static Map<String, List<Note>> get groupedByCategory {
    final Map<String, List<Note>> grouped = {};
    for (final note in notes.where((n) => n.status == 'active')) {
      final key = note.displayCategory;
      grouped.putIfAbsent(key, () => []);
      grouped[key]!.add(note);
    }
    return grouped;
  }

  static void addNote(Note note) {
    notes.insert(0, note);
    // Kategori baru otomatis muncul sebagai card di halaman My Notes.
    addCategory(note.displayCategory);
  }

  static void deleteNote(Note note) {
    notes.removeWhere((n) => n.id == note.id);
  }

  static void restoreNote(int index, Note note) {
    final safeIndex = index.clamp(0, notes.length);
    notes.insert(safeIndex, note);
  }
}