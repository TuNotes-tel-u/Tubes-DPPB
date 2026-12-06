import 'package:flutter/material.dart';
import '../models/reading.dart';
import '../theme/app_theme.dart';

class ReadingFormScreen extends StatefulWidget {
  const ReadingFormScreen({super.key});

  @override
  State<ReadingFormScreen> createState() => _ReadingFormScreenState();
}

class _ReadingFormScreenState extends State<ReadingFormScreen> {
  final formKey = GlobalKey<FormState>();
  final titleController = TextEditingController();
  final categoryController = TextEditingController();
  final courseController = TextEditingController();

  void saveReading() {
    if (formKey.currentState!.validate()) {
      final reading = Reading(
        id: DateTime.now().millisecondsSinceEpoch,
        noteTitle: titleController.text.trim(),
        category: categoryController.text.trim().isEmpty
            ? 'Umum'
            : categoryController.text.trim(),
        course: courseController.text.trim().isEmpty
            ? 'Umum'
            : courseController.text.trim(),
        status: 'Belum Dibaca',
        progress: 0,
      );

      Navigator.pop(context, reading);
    }
  }

  @override
  void dispose() {
    titleController.dispose();
    categoryController.dispose();
    courseController.dispose();
    super.dispose();
  }

  Widget inputField(
    String label,
    TextEditingController controller, {
    bool requiredField = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextFormField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          filled: true,
          fillColor: kSurface,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
        validator: requiredField
            ? (value) {
                if (value == null || value.trim().isEmpty) {
                  return '$label harus diisi';
                }
                if (value.trim().length < 3) {
                  return '$label minimal 3 karakter';
                }
                return null;
              }
            : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBackground,
      appBar: AppBar(
        title: const Text('Tambah Catatan Bacaan'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: formKey,
          child: Column(
            children: [
              inputField(
                'Judul Catatan',
                titleController,
                requiredField: true,
              ),
              inputField('Kategori', categoryController),
              inputField('Mata Kuliah', courseController),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: saveReading,
                  child: const Text('Simpan Catatan'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
