import 'package:flutter/material.dart';

import '../models/tunotes_models.dart';
import '../services/api_client.dart';
import '../services/course_entry_service.dart';
import '../theme/app_theme.dart';
import '../utils/api_error.dart';
import '../utils/date_format_id.dart';
import '../utils/notifier.dart';

/// Isi lengkap satu catatan atau tugas.
class EntryDetailScreen extends StatefulWidget {
  final EntryDetailArgs args;

  const EntryDetailScreen({super.key, required this.args});

  @override
  State<EntryDetailScreen> createState() => _EntryDetailScreenState();
}

class _EntryDetailScreenState extends State<EntryDetailScreen> {
  late CourseEntry _entry = widget.args.entry;
  bool _isBusy = false;

  int get _courseId => widget.args.course.id!;
  String get _label => _entry.isHomework ? 'Tugas' : 'Catatan';

  Future<void> _edit() async {
    final saved = await Navigator.pushNamed(
      context,
      '/entry-form',
      arguments: EntryFormArgs(
        courseId: _courseId,
        isHomework: _entry.isHomework,
        entry: _entry,
      ),
    );
    if (!mounted || saved is! CourseEntry) return;
    setState(() => _entry = saved);
    showAppSnackBar(
      context,
      '$_label "${saved.title}" berhasil diperbarui.',
      backgroundColor: kSuccess,
    );
  }

  Future<void> _setDone(bool isDone) async {
    setState(() => _isBusy = true);
    try {
      final saved = await CourseEntryService.setDone(
        _courseId,
        _entry.id!,
        isDone,
      );
      if (mounted) setState(() => _entry = saved);
    } on ApiException catch (e) {
      if (mounted) handleApiError(context, e);
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  Future<void> _delete() async {
    final confirmed = await showConfirmDialog(
      context,
      title: 'Hapus $_label?',
      message: 'Yakin ingin menghapus "${_entry.title}"?',
      confirmLabel: 'Hapus',
    );
    if (!confirmed || !mounted) return;
    setState(() => _isBusy = true);
    try {
      await CourseEntryService.deleteEntry(_courseId, _entry.id!);
      if (!mounted) return;
      showAppSnackBar(
        context,
        '$_label "${_entry.title}" berhasil dihapus.',
        backgroundColor: kSuccess,
      );
      Navigator.pop(context);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _isBusy = false);
      handleApiError(context, e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: kBackground,
      appBar: AppBar(
        title: Text('Detail $_label'),
        backgroundColor: kSurface,
        surfaceTintColor: Colors.transparent,
        actions: [
          IconButton(
            tooltip: 'Edit',
            onPressed: _isBusy ? null : _edit,
            icon: const Icon(Icons.edit_rounded),
          ),
          IconButton(
            tooltip: 'Hapus',
            onPressed: _isBusy ? null : _delete,
            icon: const Icon(Icons.delete_outline_rounded, color: kError),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              widget.args.course.name,
              style: textTheme.bodyMedium?.copyWith(color: kPrimary),
            ),
            const SizedBox(height: 4),
            Text(
              _entry.title,
              style: textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '${_entry.isHomework ? 'Tenggat' : 'Tanggal'}: '
              '${formatDateId(_entry.date)}',
              style: textTheme.bodyMedium?.copyWith(color: kTextSecondary),
            ),
            if (_entry.isHomework)
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                title: const Text('Sudah dikerjakan'),
                value: _entry.isDone,
                onChanged: _isBusy ? null : (value) => _setDone(value!),
              ),
            const SizedBox(height: 12),
            Card(
              margin: EdgeInsets.zero,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  _entry.content.isEmpty ? 'Belum ada isi.' : _entry.content,
                  style: textTheme.bodyLarge?.copyWith(height: 1.5),
                ),
              ),
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: () => Navigator.pushNamed(
                context,
                '/notes-ai',
                arguments: EntryDetailArgs(
                  course: widget.args.course,
                  entry: _entry,
                ),
              ),
              icon: const Icon(Icons.smart_toy_rounded),
              label: const Text('Tanya Notes AI'),
            ),
          ],
        ),
      ),
    );
  }
}
