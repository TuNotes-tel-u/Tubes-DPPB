import '../models/note_model.dart';
import '../models/reading.dart';
import 'notes_repository.dart';

// Data awal Notes Read yang terhubung dengan catatan di NotesRepository
List<Reading> readingList = _seedReadings();

List<Reading> _seedReadings() {
  const seeds = [
    {'id': 3, 'status': 'Sedang Dipelajari', 'progress': 50},
    {'id': 1, 'status': 'Selesai', 'progress': 100},
    {'id': 4, 'status': 'Belum Dibaca', 'progress': 0},
  ];

  final result = <Reading>[];
  for (final s in seeds) {
    final note = NotesRepository.notes.where(
      (n) => n.id == s['id'] && n.status == 'active',
    );
    if (note.isEmpty) continue;
    result.add(readingFromNote(
      note.first,
      status: s['status'] as String,
      progress: s['progress'] as int,
    ));
  }
  return result;
}

// Membuat objek Reading dari catatan TuNotes
Reading readingFromNote(
  Note note, {
  String status = 'Belum Dibaca',
  int progress = 0,
}) =>
    Reading(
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

// Menentukan status otomatis dari nilai progress
String statusForProgress(int progress) {
  if (progress <= 0) return 'Belum Dibaca';
  if (progress >= 100) return 'Selesai';
  return 'Sedang Dipelajari';
}

bool isNoteInReadingList(int noteId) =>
    readingList.any((r) => r.noteId == noteId);

const List<String> readingStatuses = [
  'Belum Dibaca',
  'Sedang Dipelajari',
  'Selesai',
];
