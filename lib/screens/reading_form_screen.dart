import 'package:flutter/material.dart';
import '../models/note_model.dart';
import '../theme/app_theme.dart';
import '../utils/notes_repository.dart';
import '../utils/reading_data.dart';

/// Memilih catatan yang sudah dibuat di My Notes untuk dibaca lebih lanjut
/// di halaman Notes Read. Bisa memilih lebih dari satu catatan.
class ReadingFormScreen extends StatefulWidget {
  const ReadingFormScreen({super.key});

  @override
  State<ReadingFormScreen> createState() => _ReadingFormScreenState();
}

class _ReadingFormScreenState extends State<ReadingFormScreen> {
  final TextEditingController _searchController = TextEditingController();
  final Set<int> _selectedIds = {};

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Note> get _availableNotes {
    final query = _searchController.text.trim().toLowerCase();
    return NotesRepository.notes.where((note) {
      if (note.status != 'active') return false;
      if (isNoteInReadingList(note.id)) return false;
      if (query.isEmpty) return true;
      return note.displayTitle.toLowerCase().contains(query) ||
          note.courseName.toLowerCase().contains(query) ||
          (note.lecturerName ?? '').toLowerCase().contains(query);
    }).toList();
  }

  void _toggle(Note note) {
    setState(() {
      if (_selectedIds.contains(note.id)) {
        _selectedIds.remove(note.id);
      } else {
        _selectedIds.add(note.id);
      }
    });
  }

  void _submit() {
    final selectedNotes = NotesRepository.notes
        .where((note) => _selectedIds.contains(note.id))
        .toList();
    Navigator.pop(
      context,
      selectedNotes.map((note) => readingFromNote(note)).toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final notes = _availableNotes;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_rounded,
            color: Color(0xFF0F172A),
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Tambah ke Notes Read',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Color(0xFF0F172A),
          ),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 42,
                              height: 42,
                              decoration: BoxDecoration(
                                color: const Color(0xFFEFF6FF),
                                borderRadius: BorderRadius.circular(11),
                              ),
                              child: const Icon(
                                Icons.collections_bookmark_rounded,
                                color: Color(0xFF2563EB),
                                size: 22,
                              ),
                            ),
                            const SizedBox(width: 12),
                            const Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Pilih Catatan dari My Notes',
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF0F172A),
                                    ),
                                  ),
                                  SizedBox(height: 3),
                                  Text(
                                    'Catatan yang pernah kamu buat bisa ditambahkan ke daftar bacaan.',
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      height: 1.35,
                                      color: Color(0xFF64748B),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Container(
                          height: 44,
                          decoration: BoxDecoration(
                            color: const Color(0xFFF8FAFC),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: const Color(0xFFE2E8F0)),
                          ),
                          child: TextField(
                            controller: _searchController,
                            onChanged: (_) => setState(() {}),
                            decoration: const InputDecoration(
                              hintText: 'Cari catatan atau mata kuliah...',
                              hintStyle: TextStyle(
                                fontSize: 13,
                                color: Color(0xFF94A3B8),
                              ),
                              prefixIcon: Icon(
                                Icons.search_rounded,
                                size: 20,
                                color: Color(0xFF94A3B8),
                              ),
                              border: InputBorder.none,
                              contentPadding:
                                  EdgeInsets.symmetric(vertical: 11),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: notes.isEmpty
                      ? _buildEmptyState()
                      : ListView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                          itemCount: notes.length,
                          itemBuilder: (context, index) {
                            final note = notes[index];
                            return _buildNoteTile(note);
                          },
                        ),
                ),
                Container(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    border: Border(
                      top: BorderSide(color: Color(0xFFE2E8F0)),
                    ),
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 728),
                      child: SizedBox(
                        width: double.infinity,
                        height: 46,
                        child: FilledButton.icon(
                          onPressed:
                              _selectedIds.isEmpty ? null : _submit,
                          icon: const Icon(Icons.add_rounded, size: 20),
                          label: Text(
                            _selectedIds.isEmpty
                                ? 'Pilih catatan terlebih dahulu'
                                : 'Tambahkan ${_selectedIds.length} Catatan',
                          ),
                          style: FilledButton.styleFrom(
                            backgroundColor: kPrimary,
                            foregroundColor: Colors.white,
                            disabledBackgroundColor:
                                const Color(0xFFE2E8F0),
                            disabledForegroundColor:
                                const Color(0xFF94A3B8),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                            textStyle: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNoteTile(Note note) {
    final bool selected = _selectedIds.contains(note.id);
    final style = _fileStyle(note.fileType);

    return GestureDetector(
      onTap: () => _toggle(note),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? const Color(0xFF2563EB) : const Color(0xFFE2E8F0),
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: style.bgColor,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(style.icon, color: style.iconColor, size: 21),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    note.displayTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF0F172A),
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${note.courseName} · ${note.displayCategory}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF64748B),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                color: selected ? const Color(0xFF2563EB) : Colors.white,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(
                  color: selected
                      ? const Color(0xFF2563EB)
                      : const Color(0xFFCBD5E1),
                  width: 1.5,
                ),
              ),
              child: selected
                  ? const Icon(Icons.check_rounded, size: 15, color: Colors.white)
                  : null,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: const BoxDecoration(
                color: Color(0xFFEFF6FF),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.menu_book_rounded,
                color: Color(0xFF2563EB),
                size: 30,
              ),
            ),
            const SizedBox(height: 14),
            const Text(
              'Semua catatan sudah ada di Notes Read',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: Color(0xFF0F172A),
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Upload catatan baru di My Notes untuk menambah bahan bacaan.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12.5,
                height: 1.4,
                color: Color(0xFF64748B),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

_FileStyle _fileStyle(String fileType) {
  switch (fileType.toLowerCase()) {
    case 'ppt':
    case 'pptx':
      return const _FileStyle(
        icon: Icons.science_outlined,
        iconColor: Color(0xFF7C3AED),
        bgColor: Color(0xFFF3E8FF),
      );
    case 'doc':
    case 'docx':
      return const _FileStyle(
        icon: Icons.description_outlined,
        iconColor: Color(0xFF059669),
        bgColor: Color(0xFFD1FAE5),
      );
    case 'xlsx':
      return const _FileStyle(
        icon: Icons.table_chart_outlined,
        iconColor: Color(0xFF16A34A),
        bgColor: Color(0xFFDCFCE7),
      );
    default:
      return const _FileStyle(
        icon: Icons.picture_as_pdf_outlined,
        iconColor: Color(0xFF2563EB),
        bgColor: Color(0xFFDBEAFE),
      );
  }
}

class _FileStyle {
  final IconData icon;
  final Color iconColor;
  final Color bgColor;

  const _FileStyle({
    required this.icon,
    required this.iconColor,
    required this.bgColor,
  });
}
