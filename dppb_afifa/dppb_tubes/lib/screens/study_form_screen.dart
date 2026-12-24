import 'package:flutter/material.dart';
import '../models/tunotes_models.dart';
import '../theme/app_theme.dart';

class StudyFormScreen extends StatefulWidget {
  final FormArgs formArgs;

  const StudyFormScreen({
    super.key,
    required this.formArgs,
  });

  @override
  State<StudyFormScreen> createState() => _StudyFormScreenState();
}

class _StudyFormScreenState extends State<StudyFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final FormMode _mode;
  late final CourseItem? _course;
  late final CourseNote? _note;
  late final String _semester;
  late final bool _isHomework;

  // Controllers for Course fields
  final _courseNameController = TextEditingController();
  final _courseCodeController = TextEditingController();
  final _sksController = TextEditingController(text: '3');
  final _semesterController = TextEditingController();
  final _instructorController = TextEditingController();
  final _locationController = TextEditingController();
  final _startDateController = TextEditingController();
  final _linkController = TextEditingController();
  Color _selectedIconColor = kPrimary;
  IconData _selectedIconData = Icons.menu_book_rounded;

  // Controllers for Note fields
  final _noteTitleController = TextEditingController();
  final _noteDateController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final args = widget.formArgs;
    _mode = args.mode;
    _course = args.course;
    _note = args.note;
    _isHomework = args.isHomework;
    _semester = args.semesterKey ?? args.course?.semester ?? '2024 Fall';
    _semesterController.text = _semester;

    if (_mode == FormMode.edit) {
      if (_note != null) {
        _noteTitleController.text = _note.title;
        _noteDateController.text = _note.date;
      } else if (_course != null) {
        _courseNameController.text = _course.name;
        _courseCodeController.text = _course.code;
        _sksController.text = _course.sks.toString();
        _instructorController.text = _course.instructor;
        _locationController.text = _course.location;
        _startDateController.text = _course.startDate;
        _linkController.text = _course.link;
        _selectedIconColor = _course.iconColor;
        _selectedIconData = _course.iconData;
      }
    }
  }

  @override
  void dispose() {
    _courseNameController.dispose();
    _courseCodeController.dispose();
    _sksController.dispose();
    _semesterController.dispose();
    _instructorController.dispose();
    _locationController.dispose();
    _startDateController.dispose();
    _linkController.dispose();
    _noteTitleController.dispose();
    _noteDateController.dispose();
    super.dispose();
  }

  bool get _isNoteForm =>
      _note != null || (_mode == FormMode.add && _course != null);

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: kBackground,
      appBar: AppBar(
        title: Text(
          _isNoteForm
              ? (_mode == FormMode.edit
                  ? 'Edit Catatan'
                  : (_isHomework ? 'Tambah Tugas' : 'Tambah Catatan'))
              : (_mode == FormMode.edit
                  ? 'Edit Mata Kuliah'
                  : 'Tambah Mata Kuliah'),
          style: textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w700,
            color: kTextPrimary,
          ),
        ),
        centerTitle: true,
        backgroundColor: kSurface,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: kTextPrimary),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (_isNoteForm)
                  ..._buildNoteFields(textTheme)
                else
                  ..._buildCourseFields(textTheme),
                const SizedBox(height: 24),
                _buildActionButtons(textTheme),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _buildCourseFields(TextTheme textTheme) {
    return [
      Text(
        'Informasi Mata Kuliah',
        style: textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.w700,
          color: kTextPrimary,
        ),
      ),
      const SizedBox(height: 16),
      _buildTextField(
        controller: _courseNameController,
        label: 'Nama Mata Kuliah',
        hint: 'Contoh: Kalkulus II',
        icon: Icons.menu_book_rounded,
        validator: (value) {
          if (value == null || value.trim().isEmpty) {
            return 'Nama mata kuliah wajib diisi';
          }
          return null;
        },
      ),
      const SizedBox(height: 16),
      _buildTextField(
        controller: _courseCodeController,
        label: 'Kode Mata Kuliah',
        hint: 'Contoh: MAT201',
        icon: Icons.badge_rounded,
        validator: (value) {
          if (value == null || value.trim().isEmpty) {
            return 'Kode mata kuliah wajib diisi';
          }
          return null;
        },
      ),
      const SizedBox(height: 16),
      _buildTextField(
        controller: _sksController,
        label: 'SKS (1-6)',
        hint: 'Contoh: 3',
        icon: Icons.format_list_numbered_rounded,
        keyboardType: TextInputType.number,
        validator: (value) {
          if (value == null || value.trim().isEmpty) {
            return 'SKS wajib diisi';
          }
          final sks = int.tryParse(value.trim());
          if (sks == null || sks < 1 || sks > 6) {
            return 'SKS harus antara 1-6';
          }
          return null;
        },
      ),
      const SizedBox(height: 16),
      _buildTextField(
        controller: _semesterController,
        label: 'Semester',
        hint: 'Contoh: 2024 Fall',
        icon: Icons.calendar_month_rounded,
        readOnly: true,
      ),
      const SizedBox(height: 16),
      _buildTextField(
        controller: _instructorController,
        label: 'Dosen Pengampu',
        hint: 'Contoh: Dr. Ahmad Santoso',
        icon: Icons.person_rounded,
        validator: (value) {
          if (value == null || value.trim().isEmpty) {
            return 'Nama dosen wajib diisi';
          }
          return null;
        },
      ),
      const SizedBox(height: 16),
      _buildTextField(
        controller: _locationController,
        label: 'Ruang & Gedung',
        hint: 'Contoh: Ruang A-101, Gedung 1',
        icon: Icons.location_on_rounded,
        validator: (value) {
          if (value == null || value.trim().isEmpty) {
            return 'Lokasi wajib diisi';
          }
          return null;
        },
      ),
      const SizedBox(height: 16),
      _buildTextField(
        controller: _startDateController,
        label: 'Tanggal Mulai',
        hint: 'Contoh: September 1, 2024',
        icon: Icons.calendar_today_rounded,
        readOnly: true,
        onTap: () => _selectDate(context, _startDateController),
        validator: (value) {
          if (value == null || value.trim().isEmpty) {
            return 'Tanggal mulai wajib diisi';
          }
          return null;
        },
      ),
      const SizedBox(height: 16),
      _buildTextField(
        controller: _linkController,
        label: 'Link Mata Kuliah',
        hint: 'https://course.example.com/...',
        icon: Icons.link_rounded,
        keyboardType: TextInputType.url,
        validator: (value) {
          if (value != null &&
              value.trim().isNotEmpty &&
              !value.trim().startsWith('http')) {
            return 'Link harus diawali http:// atau https://';
          }
          return null;
        },
      ),
      const SizedBox(height: 16),
      Text(
        'Warna Ikon',
        style: textTheme.titleSmall?.copyWith(
          fontWeight: FontWeight.w600,
          color: kTextPrimary,
        ),
      ),
      const SizedBox(height: 12),
      _buildColorSelector(),
      const SizedBox(height: 16),
      Text(
        'Ikon Mata Kuliah',
        style: textTheme.titleSmall?.copyWith(
          fontWeight: FontWeight.w600,
          color: kTextPrimary,
        ),
      ),
      const SizedBox(height: 12),
      _buildIconSelector(),
    ];
  }

  List<Widget> _buildNoteFields(TextTheme textTheme) {
    return [
      Text(
        _isHomework ? 'Informasi Tugas' : 'Informasi Catatan',
        style: textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.w700,
          color: kTextPrimary,
        ),
      ),
      const SizedBox(height: 16),
      _buildTextField(
        controller: _noteTitleController,
        label: _isHomework ? 'Judul Tugas' : 'Judul Catatan',
        hint: 'Contoh: Integral Tak Tentu',
        icon: Icons.title_rounded,
        validator: (value) {
          if (value == null || value.trim().isEmpty) {
            return 'Judul wajib diisi';
          }
          return null;
        },
      ),
      const SizedBox(height: 16),
      _buildTextField(
        controller: _noteDateController,
        label: 'Tanggal',
        hint: 'Contoh: October 15, 2024',
        icon: Icons.calendar_today_rounded,
        readOnly: true,
        onTap: () => _selectDate(context, _noteDateController),
        validator: (value) {
          if (value == null || value.trim().isEmpty) {
            return 'Tanggal wajib diisi';
          }
          return null;
        },
      ),
    ];
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    String? Function(String?)? validator,
    bool readOnly = false,
    VoidCallback? onTap,
    TextInputType? keyboardType,
  }) {
    return TextFormField(
      controller: controller,
      readOnly: readOnly,
      onTap: onTap,
      keyboardType: keyboardType,
      validator: validator,
      style: const TextStyle(color: kTextPrimary, fontSize: 15),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon, color: kPrimary, size: 22),
        filled: true,
        fillColor: kSurface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: kBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: kBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: kPrimary, width: 2),
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      ),
    );
  }

  Widget _buildColorSelector() {
    final colors = [
      {'color': kPrimary, 'name': 'Biru'},
      {'color': kSuccess, 'name': 'Hijau'},
      {'color': kWarning, 'name': 'Kuning'},
      {'color': kPurple, 'name': 'Ungu'},
      {'color': kError, 'name': 'Merah'},
      {'color': const Color(0xFF06B6D4), 'name': 'Cyan'},
    ];

    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: colors.map((c) {
        final color = c['color'] as Color;
        final name = c['name'] as String;
        final isSelected = _selectedIconColor == color;

        return InkWell(
          onTap: () => setState(() => _selectedIconColor = color),
          borderRadius: BorderRadius.circular(12),
          child: Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isSelected ? color : kBorder,
                width: isSelected ? 2.5 : 1,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                    color: isSelected ? color : kTextSecondary,
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildIconSelector() {
    final icons = [
      Icons.menu_book_rounded,
      Icons.functions_rounded,
      Icons.memory_rounded,
      Icons.science_rounded,
      Icons.storage_rounded,
      Icons.router_rounded,
      Icons.psychology_rounded,
      Icons.code_rounded,
      Icons.calculate_rounded,
      Icons.biotech_rounded,
      Icons.computer_rounded,
      Icons.language_rounded,
    ];

    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: icons.map((icon) {
        final isSelected = _selectedIconData == icon;

        return InkWell(
          onTap: () => setState(() => _selectedIconData = icon),
          borderRadius: BorderRadius.circular(12),
          child: Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: isSelected
                  ? _selectedIconColor.withValues(alpha: 0.15)
                  : kSurface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isSelected ? _selectedIconColor : kBorder,
                width: isSelected ? 2.5 : 1,
              ),
            ),
            child: Icon(
              icon,
              color: isSelected ? _selectedIconColor : kTextSecondary,
              size: 24,
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildActionButtons(TextTheme textTheme) {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: () => Navigator.pop(context),
            style: OutlinedButton.styleFrom(
              foregroundColor: kTextPrimary,
              side: const BorderSide(color: kBorder),
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: const Text('Batal'),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: FilledButton(
            onPressed: _submitForm,
            style: FilledButton.styleFrom(
              backgroundColor: kPrimary,
              foregroundColor: kOnPrimary,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child:
                Text(_mode == FormMode.edit ? 'Simpan Perubahan' : 'Tambahkan'),
          ),
        ),
      ],
    );
  }

  Future<void> _selectDate(
    BuildContext context,
    TextEditingController controller,
  ) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );

    if (picked != null) {
      const months = [
        'January',
        'February',
        'March',
        'April',
        'May',
        'June',
        'July',
        'August',
        'September',
        'October',
        'November',
        'December',
      ];
      controller.text =
          '${months[picked.month - 1]} ${picked.day}, ${picked.year}';
    }
  }

  void _submitForm() {
    if (!_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Mohon lengkapi semua field yang wajib diisi'),
          backgroundColor: kError,
        ),
      );
      return;
    }

    if (_isNoteForm) {
      final resultNote = CourseNote(
        id: _note?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
        title: _noteTitleController.text.trim(),
        date: _noteDateController.text.trim(),
        isHomework: _note?.isHomework ?? _isHomework,
      );
      Navigator.pop(context, resultNote);
      return;
    }

    final resultCourse = CourseItem(
      id: _course?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
      name: _courseNameController.text.trim(),
      code: _courseCodeController.text.trim(),
      sks: int.parse(_sksController.text.trim()),
      semester: _semester,
      instructor: _instructorController.text.trim(),
      location: _locationController.text.trim(),
      startDate: _startDateController.text.trim(),
      link: _linkController.text.trim(),
      iconColor: _selectedIconColor,
      iconData: _selectedIconData,
      notes: _course?.notes ?? const [],
    );
    Navigator.pop(context, resultCourse);
  }
}
