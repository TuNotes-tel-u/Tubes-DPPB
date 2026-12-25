import '../models/tunotes_models.dart';

/// Jawaban Notes AI untuk satu catatan.
///
/// Sementara diproses di perangkat dengan memilih kalimat dari isi catatan,
/// belum memakai model AI. Kalau layanan AI sudah tersedia di server, cukup
/// ganti isi method [ask].
class NotesAiService {
  static const summarize = 'Ringkas catatan ini';
  static const keyPoints = 'Tampilkan poin penting';
  static const makeQuiz = 'Buat soal latihan';
  static const notFound = 'Tidak ada bagian catatan yang membahas itu.';
  static const emptyNote =
      'Catatan ini belum ada isinya, jadi belum bisa dibaca.';

  static Future<String> ask(CourseEntry note, String question) async {
    final sentences = _sentences(note.content);
    if (sentences.isEmpty) {
      return emptyNote;
    }
    final text = question.toLowerCase();
    if (text.contains('ringkas') || text.contains('rangkum')) {
      return _pickImportant(sentences, 2).join(' ');
    }
    if (text.contains('poin')) {
      return sentences.map((s) => '• $s').join('\n');
    }
    if (text.contains('soal') || text.contains('latihan')) {
      return _quiz(sentences);
    }
    return _search(sentences, text);
  }

  static List<String> _sentences(String content) => content
      .split(RegExp(r'(?<=[.!?])\s+|\n+'))
      .map((s) => s.trim())
      .where((s) => s.isNotEmpty)
      .toList();

  static const _commonWords = {
    'yang', 'dan', 'atau', 'untuk', 'dengan', 'dari', 'adalah', 'dipakai',
    'pada', 'saat', 'jadi', 'bisa', 'kalau', 'supaya', 'tidak', 'lewat', //
    'apa', 'itu', 'ini', 'bagaimana', 'kenapa', 'jelaskan', 'fungsi', 'catatan',
  };

  static List<String> _keywords(String text) =>
      RegExp(r'[a-z0-9_]+')
          .allMatches(text.toLowerCase())
          .map((m) => m[0]!)
          .where((word) => word.length > 2 && !_commonWords.contains(word))
          .toList();

  /// Kalimat yang katanya paling sering muncul, urutannya tetap seperti asli.
  static List<String> _pickImportant(List<String> sentences, int count) {
    if (sentences.length <= count) return sentences;
    final frequency = <String, int>{};
    for (final word in sentences.expand(_keywords)) {
      frequency[word] = (frequency[word] ?? 0) + 1;
    }
    int score(String s) =>
        _keywords(s).toSet().fold(0, (sum, word) => sum + frequency[word]!);

    final best = ([
      ...sentences,
    ]..sort((a, b) => score(b).compareTo(score(a)))).take(count).toSet();
    return sentences.where(best.contains).toList();
  }

  /// Soal isian: kata terpanjang di tiap kalimat dikosongkan.
  static String _quiz(List<String> sentences) {
    final questions = <String>[];
    final answers = <String>[];
    for (final sentence in sentences.take(5)) {
      final words = _keywords(sentence);
      if (words.isEmpty) continue;
      final longest = words.reduce((a, b) => b.length > a.length ? b : a);
      final match = RegExp(
        '\\b${RegExp.escape(longest)}\\b',
        caseSensitive: false,
      ).firstMatch(sentence)!;
      final number = questions.length + 1;
      questions.add(
        '$number. ${sentence.replaceRange(match.start, match.end, '_____')}',
      );
      answers.add('$number. ${match[0]}');
    }
    if (questions.isEmpty) return 'Isi catatan terlalu pendek untuk soal.';
    return '${questions.join('\n')}\n\nJawaban:\n${answers.join('\n')}';
  }

  static String _search(List<String> sentences, String question) {
    final keywords = _keywords(question).toSet();
    final found = sentences
        .where((s) => _keywords(s).any(keywords.contains))
        .toList();
    return found.isEmpty ? notFound : found.join(' ');
  }
}
