import 'package:flutter/material.dart';

import '../models/tunotes_models.dart';
import '../services/api_client.dart';
import '../services/study_list_service.dart';
import '../theme/app_theme.dart';
import '../utils/api_error.dart';
import '../widgets/form_fields.dart';

/// Form tambah dan edit mata kuliah.
class StudyFormScreen extends StatefulWidget {
  final CourseFormArgs args;

  const StudyFormScreen({super.key, required this.args});

  @override
  State<StudyFormScreen> createState() => _StudyFormScreenState();
}

class _StudyFormScreenState extends State<StudyFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _codeController = TextEditingController();
  final _sksController = TextEditingController(text: '3');
  final _instructorController = TextEditingController();
  final _locationController = TextEditingController();
  final _linkController = TextEditingController();
  int? _semesterId;
  DateTime? _startDate;
  bool _isCompleted = false;
  bool _isSaving = false;

  bool get _isEdit => widget.args.course != null;

  @override
  void initState() {
    super.initState();
    final args = widget.args;
    // Dropdown hanya boleh memakai semester yang ada di daftar
    if (args.semesters.any((s) => s.id == args.semesterId)) {
      _semesterId = args.semesterId;
    }
    final course = args.course;
    if (course != null) {
      _nameController.text = course.name;
      _codeController.text = course.code;
      _sksController.text = course.sks.toString();
      _instructorController.text = course.instructor;
      _locationController.text = course.location;
      _linkController.text = course.link;
      _startDate = course.startDate;
      _isCompleted = course.isCompleted;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _codeController.dispose();
    _sksController.dispose();
    _instructorController.dispose();
    _locationController.dispose();
    _linkController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final course = CourseItem(
      id: widget.args.course?.id,
      semesterId: _semesterId,
      name: _nameController.text.trim(),
      code: _codeController.text.trim(),
      sks: int.parse(_sksController.text.trim()),
      instructor: _instructorController.text.trim(),
      location: _locationController.text.trim(),
      startDate: _startDate,
      link: _linkController.text.trim(),
      isCompleted: _isCompleted,
    );

    setState(() => _isSaving = true);
    try {
      final saved = _isEdit
          ? await StudyListService.updateCourse(course)
          : await StudyListService.addCourse(course);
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
        title: Text(_isEdit ? 'Edit Mata Kuliah' : 'Tambah Mata Kuliah'),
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
                  controller: _nameController,
                  label: 'Nama Mata Kuliah',
                  hint: 'Contoh: Kalkulus II',
                  icon: Icons.menu_book_rounded,
                  maxLength: 120,
                  validator: requiredField('Nama mata kuliah wajib diisi'),
                ),
                AppFormField(
                  controller: _codeController,
                  label: 'Kode Mata Kuliah',
                  hint: 'Contoh: MAT201',
                  icon: Icons.badge_rounded,
                  maxLength: 30,
                  validator: requiredField('Kode mata kuliah wajib diisi'),
                ),
                AppFormField(
                  controller: _sksController,
                  label: 'SKS (1-6)',
                  hint: 'Contoh: 3',
                  icon: Icons.format_list_numbered_rounded,
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    final sks = int.tryParse(value?.trim() ?? '');
                    if (sks == null || sks < 1 || sks > 6) {
                      return 'SKS harus antara 1-6';
                    }
                    return null;
                  },
                ),
                DropdownButtonFormField<int>(
                  initialValue: _semesterId,
                  isExpanded: true,
                  decoration: appInputDecoration(
                    label: 'Semester',
                    icon: Icons.calendar_month_rounded,
                  ),
                  items: [
                    for (final semester in widget.args.semesters)
                      DropdownMenuItem(
                        value: semester.id,
                        child: Text(
                          semester.name,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                  onChanged: (value) => _semesterId = value,
                  validator: (value) =>
                      value == null ? 'Semester wajib dipilih' : null,
                ),
                AppFormField(
                  controller: _instructorController,
                  label: 'Dosen Pengampu (opsional)',
                  hint: 'Contoh: Dr. Ahmad Santoso',
                  icon: Icons.person_rounded,
                  maxLength: 120,
                ),
                AppFormField(
                  controller: _locationController,
                  label: 'Ruang & Gedung (opsional)',
                  hint: 'Contoh: Ruang A-101, Gedung 1',
                  icon: Icons.location_on_rounded,
                  maxLength: 120,
                ),
                AppDateField(
                  label: 'Tanggal Mulai (opsional)',
                  value: _startDate,
                  onChanged: (date) => setState(() => _startDate = date),
                ),
                AppFormField(
                  controller: _linkController,
                  label: 'Link Mata Kuliah (opsional)',
                  hint: 'https://...',
                  icon: Icons.link_rounded,
                  keyboardType: TextInputType.url,
                  maxLength: 255,
                  validator: (value) {
                    final link = value?.trim() ?? '';
                    if (link.isNotEmpty &&
                        !link.startsWith('http://') &&
                        !link.startsWith('https://')) {
                      return 'Link harus diawali http:// atau https://';
                    }
                    return null;
                  },
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Mata kuliah sudah selesai'),
                  value: _isCompleted,
                  onChanged: (value) => setState(() => _isCompleted = value),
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
