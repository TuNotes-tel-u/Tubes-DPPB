import '../models/note_model.dart';
import '../models/reading.dart';
import 'notes_repository.dart';

/// Daftar catatan yang sedang dijadikan bahan bacaan.
/// Data awal diambil dari catatan yang sudah ada di [NotesRepository],
/// sehingga Notes Read terhubung dengan My Notes.
List<Reading> readingList = _seedReadings();

List<Reading> _seedReadings() {
  const seeds = [
    {'id': 3, 'status': 'Sedang Dibaca', 'progress': 45},
    {'id': 1, 'status': 'Selesai', 'progress': 100},
    {'id': 4, 'status': 'Belum Dibaca', 'progress': 0},
  ];

  final seeded = <Reading>[];
  for (final seed in seeds) {
    final note = _findNote(seed['id'] as int);
    if (note == null) continue;
    seeded.add(
      readingFromNote(
        note,
        status: seed['status'] as String,
        progress: seed['progress'] as int,
      ),
    );
  }
  return seeded;
}

Note? _findNote(int id) {
  for (final note in NotesRepository.notes) {
    if (note.id == id && note.status == 'active') return note;
  }
  return null;
}

/// Membuat entri Notes Read dari catatan yang sudah dibuat user.
Reading readingFromNote(
  Note note, {
  String status = 'Belum Dibaca',
  int progress = 0,
}) {
  return Reading(
    id: DateTime.now().microsecondsSinceEpoch + note.id,
    noteId: note.id,
    noteTitle: note.displayTitle,
    category: note.displayCategory,
    course: note.courseName,
    lecturer: note.lecturerName ?? 'Dosen Pengampu',
    fileType: note.fileType,
    description: note.description ?? '',
    tags: note.tags,
    status: status,
    progress: progress,
  );
}

/// Status mengikuti besar progress agar keduanya selalu konsisten.
String statusForProgress(int progress) {
  if (progress <= 0) return 'Belum Dibaca';
  if (progress >= 100) return 'Selesai';
  return 'Sedang Dibaca';
}

bool isNoteInReadingList(int noteId) {
  return readingList.any((reading) => reading.noteId == noteId);
}

const List<String> readingStatuses = [
  'Belum Dibaca',
  'Sedang Dibaca',
  'Selesai',
];
