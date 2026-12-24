const _months = [
  'Januari',
  'Februari',
  'Maret',
  'April',
  'Mei',
  'Juni',
  'Juli',
  'Agustus',
  'September',
  'Oktober',
  'November',
  'Desember',
];

/// 2026-12-24 -> 24 Desember 2026
String formatDateId(DateTime date) =>
    '${date.day} ${_months[date.month - 1]} ${date.year}';

/// Format tanggal yang diminta API: yyyy-MM-dd
String toApiDate(DateTime date) =>
    '${date.year}-${date.month.toString().padLeft(2, '0')}-'
    '${date.day.toString().padLeft(2, '0')}';
