import 'package:flutter/material.dart';
import '../models/note_model.dart';
import '../utils/notes_repository.dart';
import '../utils/notifier.dart';

class UploadNotesScreen extends StatefulWidget {
  final String? initialCategory;

  const UploadNotesScreen({
    super.key,
    this.initialCategory,
  });

  @override
  State<UploadNotesScreen> createState() => _UploadNotesScreenState();
}

class _UploadNotesScreenState extends State<UploadNotesScreen> {
  final _courseNameController = TextEditingController();
  final _lecturerNameController = TextEditingController();
  final _categoryController = TextEditingController();
  final _descriptionController = TextEditingController();

  String? _selectedFileName;
  String _selectedFileType = 'pdf';
  int _selectedFileSize = 2097152; // 2 MB default

  @override
  void initState() {
    super.initState();
    if (widget.initialCategory != null) {
      _categoryController.text = widget.initialCategory!;
    }
  }

  @override
  void dispose() {
    _courseNameController.dispose();
    _lecturerNameController.dispose();
    _categoryController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  // BottomSheet memilih Category Default atau mengetik kategori baru
  Future<void> _showCategoryPicker() async {
    final chosen = await showModalBottomSheet<String>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Pilih Category Default',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Atau ketik langsung nama kategori baru pada kolom input.',
                  style: TextStyle(fontSize: 12.5, color: Color(0xFF64748B)),
                ),
                const SizedBox(height: 12),
                for (final category in NotesRepository.categories)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(
                      Icons.folder_outlined,
                      color: Color(0xFF3B82F6),
                    ),
                    title: Text(category.name),
                    onTap: () => Navigator.pop(sheetContext, category.name),
                  ),
              ],
            ),
          ),
        );
      },
    );

    if (chosen != null && mounted) {
      setState(() {
        _categoryController.text = chosen;
      });
    }
  }

  // BottomSheet simulasi pemilihan file dokumen (PDF, DOCX, PPTX, XLSX)
  Future<void> _showFilePickerSheet() async {
    final sampleFiles = [
      {'name': 'rangkuman_materi_kuliah.pdf', 'type': 'pdf', 'size': 2411724},
      {'name': 'modul_praktikum_lanjut.docx', 'type': 'docx', 'size': 1572864},
      {'name': 'presentasi_kelompok.pptx', 'type': 'pptx', 'size': 3670016},
      {'name': 'analisis_data_riset.xlsx', 'type': 'xlsx', 'size': 943718},
    ];

    final picked = await showModalBottomSheet<Map<String, dynamic>>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Pilih Berkas Dokumen',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                for (final file in sampleFiles)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(
                      Icons.insert_drive_file_outlined,
                      color: Color(0xFF2563EB),
                    ),
                    title: Text(file['name'] as String),
                    subtitle: Text(
                      'Format: ${(file['type'] as String).toUpperCase()}',
                    ),
                    onTap: () => Navigator.pop(sheetContext, file),
                  ),
              ],
            ),
          ),
        );
      },
    );

    if (picked != null && mounted) {
      setState(() {
        _selectedFileName = picked['name'] as String;
        _selectedFileType = picked['type'] as String;
        _selectedFileSize = picked['size'] as int;
      });
    }
  }

  void _submitUpload() {
    final courseName = _courseNameController.text.trim();
    final lecturerName = _lecturerNameController.text.trim();
    final category = _categoryController.text.trim();
    final description = _descriptionController.text.trim();

    if (courseName.isEmpty) {
      showAppSnackBar(
        context,
        'Course Name wajib diisi!',
        backgroundColor: Colors.red.shade700,
      );
      return;
    }

    if (category.isEmpty) {
      showAppSnackBar(
        context,
        'Category wajib dipilih atau diisi!',
        backgroundColor: Colors.red.shade700,
      );
      return;
    }

    final finalFileName = _selectedFileName ??
        '${courseName.toLowerCase().replaceAll(' ', '_')}.pdf';

    final now = DateTime.now();
    final newNote = Note(
      id: now.millisecondsSinceEpoch,
      userId: NotesRepository.currentUser.id,
      title: courseName,
      courseName: courseName,
      lecturerName: lecturerName.isEmpty
          ? NotesRepository.currentUser.name
          : lecturerName,
      category: category,
      tags: [category.toLowerCase(), _selectedFileType],
      description: description,
      filePath: '/uploads/$finalFileName',
      fileName: finalFileName,
      fileSize: _selectedFileSize,
      fileType: _selectedFileType,
      pageCount: 14,
      avgRating: 5.0,
      createdAt: now,
      updatedAt: now,
    );

    NotesRepository.addNote(newNote);

    // Mengembalikan objek Note yang baru dibuat ke halaman pemanggil
    Navigator.pop(context, newNote);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: Color(0xFF0F172A)),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Ikon Upload Lingkaran Biru Muda
                    Center(
                      child: Container(
                        width: 56,
                        height: 56,
                        decoration: const BoxDecoration(
                          color: Color(0xFFEFF6FF),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.upload_rounded,
                          color: Color(0xFF3B82F6),
                          size: 28,
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Upload Your Notes',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Share your study materials with fellow students',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13,
                        color: Color(0xFF64748B),
                      ),
                    ),
                    const SizedBox(height: 22),

                    // Field 1: Course Name
                    _buildLabel('Course Name'),
                    TextField(
                      controller: _courseNameController,
                      decoration: _inputDecoration('e.g., Computer Science 101'),
                    ),
                    const SizedBox(height: 14),

                    // Field 2: Lecturer Name
                    _buildLabel('Lecturer Name'),
                    TextField(
                      controller: _lecturerNameController,
                      decoration: _inputDecoration('e.g., Dr. Smith'),
                    ),
                    const SizedBox(height: 14),

                    // Field 3: Category (Default via BottomSheet atau Custom Text)
                    _buildLabel('Category'),
                    TextField(
                      controller: _categoryController,
                      decoration: _inputDecoration('Masukkan Category').copyWith(
                        suffixIcon: IconButton(
                          tooltip: 'Pilih Category Default',
                          icon: const Icon(
                            Icons.arrow_drop_down_circle_outlined,
                            color: Color(0xFF3B82F6),
                          ),
                          onPressed: _showCategoryPicker,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Dropzone File Area
                    GestureDetector(
                      onTap: _showFilePickerSheet,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          vertical: 22,
                          horizontal: 16,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: const Color(0xFFCBD5E1),
                            width: 1.2,
                          ),
                        ),
                        child: Column(
                          children: [
                            const Icon(
                              Icons.cloud_upload_outlined,
                              size: 36,
                              color: Color(0xFF94A3B8),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              _selectedFileName ?? 'Drop your files here',
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 14.5,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF0F172A),
                              ),
                            ),
                            const SizedBox(height: 4),
                            RichText(
                              text: const TextSpan(
                                style: TextStyle(
                                  fontSize: 12.5,
                                  color: Color(0xFF64748B),
                                ),
                                children: [
                                  TextSpan(text: 'or '),
                                  TextSpan(
                                    text: 'browse',
                                    style: TextStyle(
                                      color: Color(0xFF2563EB),
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  TextSpan(text: ' to choose files'),
                                ],
                              ),
                            ),
                            const SizedBox(height: 10),
                            const Text(
                              'Supports: PDF, DOC, DOCX, TXT, PPT, PPTX\nMaximum file size: 10MB per file',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 11,
                                height: 1.4,
                                color: Color(0xFF94A3B8),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Description Multiline TextField
                    TextField(
                      controller: _descriptionController,
                      maxLines: 4,
                      decoration: _inputDecoration('Masukan teks.....'),
                    ),
                    const SizedBox(height: 20),

                    // Tombol Upload Notes
                    ElevatedButton.icon(
                      onPressed: _submitUpload,
                      icon: const Icon(Icons.upload_rounded, size: 20),
                      label: const Text(
                        'Upload Notes',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF3B82F6),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 13.5,
          fontWeight: FontWeight.w600,
          color: Color(0xFF1E293B),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(fontSize: 13.5, color: Color(0xFF94A3B8)),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Color(0xFF3B82F6), width: 1.5),
      ),
    );
  }
}