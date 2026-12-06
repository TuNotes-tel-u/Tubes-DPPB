import '../models/note_model.dart';

/// Helper filter tanggal berbasis bulan (mis. "Apr 2024").
/// Dipakai bersama oleh My Notes dan Detail My Notes agar opsi dropdown
/// selalu sesuai dengan data yang tersedia dan filter benar-benar diterapkan.
class NoteDateFilter {
  static const String allLabel = 'All Dates';

  static const List<String> _monthNames = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  static String monthLabel(DateTime date) =>
      '${_monthNames[date.month - 1]} ${date.year}';

  /// Opsi bulan terbaru lebih dulu, dimulai dari "All Dates".
  static List<String> optionsFor(Iterable<Note> notes) {
    return optionsForDates(notes.map((note) => note.createdAt));
  }

  /// Versi yang menerima tanggal langsung (dipakai card kategori My Notes).
  static List<String> optionsForDates(Iterable<DateTime> dates) {
    final months = <DateTime>{};
    for (final date in dates) {
      months.add(DateTime(date.year, date.month));
    }
    final sortedMonths = months.toList()..sort((a, b) => b.compareTo(a));
    return [allLabel, ...sortedMonths.map(monthLabel)];
  }

  static bool matches(DateTime date, String filter) =>
      filter == allLabel || monthLabel(date) == filter;
}
