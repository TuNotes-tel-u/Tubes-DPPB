import 'package:flutter/material.dart';
import '../models/note_model.dart';
import '../utils/notes_repository.dart';
import '../utils/notifier.dart';

class UpdateNotesScreen extends StatefulWidget {
  final Note note;

  const UpdateNotesScreen({
    super.key,
    required this.note,
  });

  @override
  State<UpdateNotesScreen> createState() => _UpdateNotesScreenState();
}

class _UpdateNotesScreenState extends State<UpdateNotesScreen> {
  late final TextEditingController _courseNameController;
  late final TextEditingController _lecturerNameController;
  late final TextEditingController _categoryController;
  late final TextEditingController _descriptionController;

  late String _fileName;
  late String _fileType;
  late int _fileSize;

  @override
  void initState() {
    super.initState();
    _courseNameController =
        TextEditingController(text: widget.note.displayTitle);
    _lecturerNameController =
        TextEditingController(text: widget.note.lecturerName ?? '');
    _categoryController =
        TextEditingController(text: widget.note.displayCategory);
    _descriptionController =
        TextEditingController(text: widget.note.description ?? '');

    _fileName = widget.note.fileName;
    _fileType = widget.note.fileType;
    _fileSize = widget.note.fileSize;
  }

  @override
  void dispose() {
    _courseNameController.dispose();
    _lecturerNameController.dispose();
    _categoryController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _chooseNewFile() async {
    final files = [
      {'name': 'algoritma-sorting-revisi.pdf', 'type': 'pdf', 'size': 2411724},
      {'name': 'catatan_kuliah_updated.docx', 'type': 'docx', 'size': 1677721},
      {'name': 'slide_materi_terbaru.pptx', 'type': 'pptx', 'size': 3145728},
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
                  'Pilih File Pengganti',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                for (final f in files)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.picture_as_pdf, color: Colors.red),
                    title: Text(f['name'] as String),
                    onTap: () => Navigator.pop(sheetContext, f),
                  ),
              ],
            ),
          ),
        );
      },
    );

    if (picked != null && mounted) {
      setState(() {
        _fileName = picked['name'] as String;
        _fileType = picked['type'] as String;
        _fileSize = picked['size'] as int;
      });
    }
  }

  void _saveChanges() {
    final courseName = _courseNameController.text.trim();
    final lecturerName = _lecturerNameController.text.trim();
    final category = _categoryController.text.trim();
    final description = _descriptionController.text.trim();

    if (courseName.isEmpty || category.isEmpty) {
      showAppSnackBar(
        context,
        'Course Name dan Category tidak boleh kosong!',
        backgroundColor: Colors.red.shade700,
      );
      return;
    }

    widget.note.title = courseName;
    widget.note.courseName = courseName;
    widget.note.lecturerName = lecturerName;
    widget.note.category = category;
    widget.note.description = description;
    widget.note.fileName = _fileName;
    widget.note.filePath = '/uploads/$_fileName';
    widget.note.fileType = _fileType;
    widget.note.fileSize = _fileSize;
    widget.note.updatedAt = DateTime.now();

    NotesRepository.addCategory(category);

    // Kembalikan objek Note yang diperbarui ke halaman Detail My Notes
    Navigator.pop(context, widget.note);
  }

  @override
  Widget build(BuildContext context) {
    final formattedSize =
        '${(_fileSize / (1024 * 1024)).toStringAsFixed(1)} MB';

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: Color(0xFF0F172A)),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Update Notes',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Color(0xFF0F172A),
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Column(
              children: [
                const SizedBox(height: 6),
                const Text(
                  'Update Notes',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF0F172A),
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Edit catatan kuliah yang sudah diunggah.',
                  style: TextStyle(fontSize: 13.5, color: Color(0xFF64748B)),
                ),
                const SizedBox(height: 18),

                // Form Card sesuai desain Update Notes Mobile.png
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildLabel('Course Name'),
                      TextField(
                        controller: _courseNameController,
                        decoration: _inputDecoration(),
                      ),
                      const SizedBox(height: 14),

                      _buildLabel('Lecturer Name'),
                      TextField(
                        controller: _lecturerNameController,
                        decoration: _inputDecoration(),
                      ),
                      const SizedBox(height: 14),

                      _buildLabel('Category'),
                      TextField(
                        controller: _categoryController,
                        decoration: _inputDecoration(),
                      ),
                      const SizedBox(height: 14),

                      _buildLabel('Update File (Optional)'),
                      Container(
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: const Color(0xFFCBD5E1)),
                        ),
                        child: Column(
                          children: [
                            Container(
                              width: 48,
                              height: 48,
                              decoration: const BoxDecoration(
                                color: Color(0xFFE2E8F0),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.cloud_upload_outlined,
                                color: Color(0xFF64748B),
                              ),
                            ),
                            const SizedBox(height: 10),
                            const Text(
                              'Drop your file here or browse',
                              style: TextStyle(
                                fontSize: 14.5,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF0F172A),
                              ),
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              'Supported formats: PDF, DOC, DOCX, TXT,\nPPT, PPTX (Max 10MB)',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 11.5,
                                color: Color(0xFF64748B),
                              ),
                            ),
                            const SizedBox(height: 14),

                            // Pill Info File Saat Ini
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF1F5F9),
                                borderRadius: BorderRadius.circular(10),
                                border:
                                    Border.all(color: const Color(0xFFE2E8F0)),
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.picture_as_pdf_outlined,
                                    color: Color(0xFFEF4444),
                                    size: 20,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      _fileName,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w500,
                                        color: Color(0xFF0F172A),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    formattedSize,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: Color(0xFF64748B),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 10),
                            TextButton(
                              onPressed: _chooseNewFile,
                              child: const Text(
                                'Choose New File',
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF2563EB),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),

                      _buildLabel('Description'),
                      TextField(
                        controller: _descriptionController,
                        maxLines: 4,
                        decoration: _inputDecoration(),
                      ),
                      const SizedBox(height: 20),

                      // Tombol Batalkan & Simpan Perubahan (Hijau)
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () => Navigator.pop(context),
                              style: OutlinedButton.styleFrom(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 14),
                                side:
                                    const BorderSide(color: Color(0xFFE2E8F0)),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              child: const Text(
                                'Batalkan',
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF1E293B),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            flex: 2,
                            child: ElevatedButton.icon(
                              onPressed: _saveChanges,
                              icon: const Icon(Icons.save_outlined, size: 18),
                              label: const Text(
                                'Simpan Perubahan',
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF10B981),
                                foregroundColor: Colors.white,
                                padding:
                                    const EdgeInsets.symmetric(vertical: 14),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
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

  InputDecoration _inputDecoration() {
    return InputDecoration(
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