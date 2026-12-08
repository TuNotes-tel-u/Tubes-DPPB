import 'package:flutter/material.dart';
import '../models/note_model.dart';
import '../utils/date_filter.dart';
import '../utils/notes_repository.dart';
import '../utils/notifier.dart';

class DetailMyNotesScreen extends StatefulWidget {
  final String categoryName;

  const DetailMyNotesScreen({
    super.key,
    required this.categoryName,
  });

  @override
  State<DetailMyNotesScreen> createState() => _DetailMyNotesScreenState();
}

class _DetailMyNotesScreenState extends State<DetailMyNotesScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String _statusFilter = 'All Status';
  String _dateFilter = 'All Dates';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openUploadForCategory() async {
    final result = await Navigator.pushNamed(
      context,
      '/upload-notes',
      arguments: widget.categoryName,
    );
    if (!mounted) return;
    if (result is Note) {
      setState(() {});
      showAppSnackBar(
        context,
        'Catatan "${result.displayTitle}" berhasil ditambahkan!',
        backgroundColor: Colors.green.shade700,
      );
    }
  }

  Future<void> _openUpdateNote(Note note) async {
    final result = await Navigator.pushNamed(
      context,
      '/update-notes',
      arguments: note,
    );
    if (!mounted) return;
    if (result is Note) {
      setState(() {});
      showAppSnackBar(
        context,
        'Perubahan pada "${result.displayTitle}" berhasil disimpan!',
        backgroundColor: Colors.green.shade700,
      );
    }
  }

  Future<void> _handleDeleteNote(Note note) async {
    final confirmed = await showConfirmDialog(
      context,
      title: 'Hapus Catatan?',
      message:
          'Apakah Anda yakin ingin menghapus "${note.displayTitle}" dari kategori ${widget.categoryName}?',
      confirmLabel: 'Hapus',
    );

    if (!confirmed || !mounted) return;

    final originalIndex = NotesRepository.notes.indexOf(note);
    setState(() {
      NotesRepository.deleteNote(note);
    });

    showAppSnackBar(
      context,
      'Catatan "${note.displayTitle}" dihapus.',
      action: SnackBarAction(
        label: 'BATALKAN',
        textColor: const Color(0xFF60A5FA),
        onPressed: () {
          if (!mounted) return;
          setState(() {
            NotesRepository.restoreNote(originalIndex, note);
          });
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final categoryNotes = NotesRepository.notesInCategory(widget.categoryName);

    final dateFilterOptions = NoteDateFilter.optionsFor(categoryNotes);
    final activeDateFilter = dateFilterOptions.contains(_dateFilter)
        ? _dateFilter
        : NoteDateFilter.allLabel;

    final filteredNotes = categoryNotes.where((n) {
      final q = _searchQuery.toLowerCase();
      final matchSearch = n.displayTitle.toLowerCase().contains(q) ||
          n.fileName.toLowerCase().contains(q) ||
          (n.lecturerName ?? '').toLowerCase().contains(q);
      final matchType = _statusFilter == 'All Status' ||
          n.fileType.toUpperCase() == _statusFilter;
      final matchDate = NoteDateFilter.matches(n.createdAt, activeDateFilter);
      return matchSearch && matchType && matchDate;
    }).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: Color(0xFF0F172A)),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          widget.categoryName,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Color(0xFF0F172A),
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: GestureDetector(
              onTap: _openUploadForCategory,
              child: Container(
                width: 38,
                height: 38,
                decoration: const BoxDecoration(
                  color: Color(0xFF3B82F6),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.add, color: Colors.white, size: 22),
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Filter Pills ("All Status v" & "All Dates v").
            // Dapat digeser horizontal agar tetap muat di layar sempit.
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildPillDropdown(
                    value: _statusFilter,
                    items: const ['All Status', 'PDF', 'DOCX', 'PPTX', 'XLSX'],
                    onChanged: (val) {
                      if (val != null) setState(() => _statusFilter = val);
                    },
                  ),
                  const SizedBox(width: 10),
                  _buildPillDropdown(
                    value: activeDateFilter,
                    items: dateFilterOptions,
                    onChanged: (val) {
                      if (val != null) setState(() => _dateFilter = val);
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Search Documents Input
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: TextField(
                controller: _searchController,
                onChanged: (v) => setState(() => _searchQuery = v),
                decoration: const InputDecoration(
                  hintText: 'Search documents...',
                  hintStyle: TextStyle(fontSize: 14, color: Color(0xFF94A3B8)),
                  prefixIcon:
                      Icon(Icons.search_rounded, color: Color(0xFF94A3B8)),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Daftar Dokumen pada Kategori Terpilih
            if (filteredNotes.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 48),
                child: Center(
                  child: Text('Belum ada catatan pada kategori ini.'),
                ),
              )
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: filteredNotes.length,
                itemBuilder: (context, index) {
                  final note = filteredNotes[index];
                  return _buildDocumentCard(note);
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildDocumentCard(Note note) {
    final bool isExcel = note.fileType.toLowerCase() == 'xlsx';
    final bool isDoc = note.fileType.toLowerCase().contains('doc');

    final Color badgeBg =
        isExcel ? const Color(0xFFDCFCE7) : const Color(0xFFDBEAFE);
    final Color iconColor =
        isExcel ? const Color(0xFF16A34A) : const Color(0xFF2563EB);
    final IconData docIcon = isExcel
        ? Icons.table_chart_outlined
        : (isDoc ? Icons.description_outlined : Icons.picture_as_pdf_outlined);

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: badgeBg,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(docIcon, color: iconColor, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      note.displayTitle,
                      style: const TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      note.fileName,
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: Color(0xFF64748B),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            note.lecturerName ?? 'Dr. Michael Johnson',
            style: const TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w500,
              color: Color(0xFF1E293B),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            note.formattedDate,
            style: const TextStyle(
              fontSize: 12,
              color: Color(0xFF64748B),
            ),
          ),
          const Divider(height: 22, color: Color(0xFFF1F5F9)),

          // 3 Tombol Aksi (Update, Delete, Unduh) sesuai desain Detail My Notes
          Row(
            children: [
              Expanded(
                child: _buildActionButton(
                  label: 'Update',
                  bgColor: const Color(0xFFEFF6FF),
                  textColor: const Color(0xFF2563EB),
                  onTap: () => _openUpdateNote(note),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildActionButton(
                  label: 'Delete',
                  bgColor: const Color(0xFFFEF2F2),
                  textColor: const Color(0xFFEF4444),
                  onTap: () => _handleDeleteNote(note),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildActionButton(
                  label: 'Unduh',
                  bgColor: const Color(0xFFF0FDF4),
                  textColor: const Color(0xFF16A34A),
                  onTap: () {
                    setState(() {
                      note.downloadsCount++;
                    });
                    showAppSnackBar(
                      context,
                      'Mengunduh ${note.fileName} (${note.formattedFileSize})...',
                      backgroundColor: Colors.green.shade700,
                    );
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required String label,
    required Color bgColor,
    required Color textColor,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 9),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: textColor,
          ),
        ),
      ),
    );
  }

  Widget _buildPillDropdown({
    required String value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          icon: const Icon(Icons.keyboard_arrow_down_rounded, size: 18),
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: Color(0xFF1E293B),
          ),
          items: items
              .map((e) => DropdownMenuItem(value: e, child: Text(e)))
              .toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }
}