import 'package:flutter/material.dart';

import '../models/tunotes_models.dart';
import '../services/api_client.dart';
import '../services/course_entry_service.dart';
import '../theme/app_theme.dart';
import '../utils/api_error.dart';
import '../widgets/form_fields.dart';

/// Form tambah dan edit catatan atau tugas dalam satu mata kuliah.
class EntryFormScreen extends StatefulWidget {
  final EntryFormArgs args;

  const EntryFormScreen({super.key, required this.args});

  @override
  State<EntryFormScreen> createState() => _EntryFormScreenState();
}

class _EntryFormScreenState extends State<EntryFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _titleController = TextEditingController(
    text: widget.args.entry?.title,
  );
  late final _contentController = TextEditingController(
    text: widget.args.entry?.content,
  );
  late DateTime _date = widget.args.entry?.date ?? DateTime.now();
  bool _isSaving = false;

  bool get _isEdit => widget.args.entry != null;
  String get _label => widget.args.isHomework ? 'Tugas' : 'Catatan';

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final courseId = widget.args.courseId;
    final entry = CourseEntry(
      id: widget.args.entry?.id,
      title: _titleController.text.trim(),
      content: _contentController.text.trim(),
      date: _date,
      isHomework: widget.args.isHomework,
      isDone: widget.args.entry?.isDone ?? false,
    );

    setState(() => _isSaving = true);
    try {
      final saved = _isEdit
          ? await CourseEntryService.updateEntry(courseId, entry)
          : await CourseEntryService.addEntry(courseId, entry);
      if (mounted) Navigator.pop(context, saved);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      handleApiError(context, e);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBackground,
      appBar: AppBar(
        title: Text(_isEdit ? 'Edit $_label' : 'Tambah $_label'),
        centerTitle: true,
        backgroundColor: kSurface,
        surfaceTintColor: Colors.transparent,
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              spacing: 16,
              children: [
                AppFormField(
                  controller: _titleController,
                  label: 'Judul $_label',
                  hint: 'Contoh: Integral Tak Tentu',
                  icon: Icons.title_rounded,
                  maxLength: 150,
                  validator: requiredField('Judul wajib diisi'),
                ),
                AppDateField(
                  label: widget.args.isHomework ? 'Tenggat' : 'Tanggal',
                  value: _date,
                  onChanged: (date) => setState(() => _date = date),
                ),
                AppFormField(
                  controller: _contentController,
                  label: 'Isi (opsional)',
                  hint: 'Tulis isi $_label',
                  icon: Icons.notes_rounded,
                  maxLength: 5000,
                  maxLines: 6,
                ),
                FormButtons(
                  isSaving: _isSaving,
                  saveLabel: _isEdit ? 'Simpan Perubahan' : 'Tambahkan',
                  onSave: _save,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
