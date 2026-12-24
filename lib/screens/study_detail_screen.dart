import 'dart:async';

import 'package:flutter/material.dart';

import '../models/tunotes_models.dart';
import '../services/api_client.dart';
import '../services/course_entry_service.dart';
import '../services/study_list_service.dart';
import '../theme/app_theme.dart';
import '../utils/api_error.dart';
import '../utils/notifier.dart';
import '../widgets/detail/course_detail_card.dart';
import '../widgets/detail/detail_app_bar.dart';
import '../widgets/detail/entry_card.dart';
import '../widgets/load_state.dart';

/// Detail mata kuliah beserta daftar catatan dan tugasnya.
class StudyDetailScreen extends StatefulWidget {
  final CourseItem initialCourse;

  const StudyDetailScreen({super.key, required this.initialCourse});

  @override
  State<StudyDetailScreen> createState() => _StudyDetailScreenState();
}

class _StudyDetailScreenState extends State<StudyDetailScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  late CourseItem _course = widget.initialCourse;
  List<Semester> _semesters = [];
  List<CourseEntry> _notes = [];
  List<CourseEntry> _homework = [];
  bool _isLoaded = false;
  String? _errorMessage;

  bool get _isHomeworkTab => _tabController.index == 1;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this)
      ..addListener(() => setState(() {}));
    _loadData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    final courseId = _course.id!;
    try {
      final (course, semesters, notes, homework) = await (
        StudyListService.fetchCourse(courseId),
        StudyListService.fetchSemesters(),
        CourseEntryService.fetchEntries(courseId, isHomework: false),
        CourseEntryService.fetchEntries(courseId, isHomework: true),
      ).wait;
      if (!mounted) return;
      setState(() {
        _course = course;
        _semesters = semesters;
        _notes = notes;
        _homework = homework;
        _isLoaded = true;
        _errorMessage = null;
      });
    } on ParallelWaitError catch (e) {
      final (a, b, c, d) =
          e.errors as (AsyncError?, AsyncError?, AsyncError?, AsyncError?);
      final cause = (a ?? b ?? c ?? d)!.error;
      if (!mounted) return;
      final error = cause is ApiException
          ? cause
          : const ApiException('Data dari server tidak bisa dibaca.');
      if (!_isLoaded) setState(() => _errorMessage = error.message);
      handleApiError(context, error);
    }
  }

  void _retry() {
    setState(() => _errorMessage = null);
    _loadData();
  }

  Future<void> _editCourse() async {
    final saved = await Navigator.pushNamed(
      context,
      '/study-form',
      arguments: CourseFormArgs(
        semesters: _semesters,
        semesterId: _course.semesterId,
        course: _course,
      ),
    );
    if (!mounted || saved is! CourseItem) return;
    showAppSnackBar(
      context,
      'Mata kuliah "${saved.name}" berhasil diperbarui.',
      backgroundColor: kSuccess,
    );
    await _loadData();
  }

  Future<void> _openEntryForm([CourseEntry? entry]) async {
    final saved = await Navigator.pushNamed(
      context,
      '/entry-form',
      arguments: EntryFormArgs(
        courseId: _course.id!,
        isHomework: entry?.isHomework ?? _isHomeworkTab,
        entry: entry,
      ),
    );
    if (!mounted || saved is! CourseEntry) return;
    showAppSnackBar(
      context,
      entry == null
          ? '"${saved.title}" berhasil ditambahkan.'
          : '"${saved.title}" berhasil diperbarui.',
      backgroundColor: kSuccess,
    );
    await _loadData();
  }

  Future<void> _openEntryDetail(CourseEntry entry) async {
    await Navigator.pushNamed(
      context,
      '/entry-detail',
      arguments: EntryDetailArgs(course: _course, entry: entry),
    );
    if (mounted) await _loadData();
  }

  Future<void> _toggleDone(CourseEntry entry) async {
    try {
      await CourseEntryService.setDone(_course.id!, entry.id!, !entry.isDone);
      if (mounted) await _loadData();
    } on ApiException catch (e) {
      if (mounted) handleApiError(context, e);
    }
  }

  Future<void> _deleteEntry(CourseEntry entry) async {
    final confirmed = await showConfirmDialog(
      context,
      title: entry.isHomework ? 'Hapus Tugas?' : 'Hapus Catatan?',
      message: 'Yakin ingin menghapus "${entry.title}"?',
      confirmLabel: 'Hapus',
    );
    if (!confirmed) return;
    try {
      await CourseEntryService.deleteEntry(_course.id!, entry.id!);
      if (!mounted) return;
      showAppSnackBar(
        context,
        '"${entry.title}" berhasil dihapus.',
        backgroundColor: kSuccess,
      );
      await _loadData();
    } on ApiException catch (e) {
      if (mounted) handleApiError(context, e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final entries = _isHomeworkTab ? _homework : _notes;

    return Scaffold(
      backgroundColor: kBackground,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _loadData,
          // Item 0 adalah info mata kuliah, item 1 pesan loading/kosong,
          // sisanya catatan atau tugas dari API.
          child: ListView.builder(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.only(bottom: 32),
            itemCount: entries.length + 2,
            itemBuilder: (context, index) {
              if (index == 0) return _buildHeader();
              if (index == 1) return _buildStatus(entries.isEmpty);
              final entry = entries[index - 2];
              return EntryCard(
                entry: entry,
                onTap: () => _openEntryDetail(entry),
                onEdit: () => _openEntryForm(entry),
                onDelete: () => _deleteEntry(entry),
                onToggleDone: entry.isHomework
                    ? () => _toggleDone(entry)
                    : null,
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildStatus(bool isEmpty) {
    if (!_isLoaded) {
      return LoadingOrError(errorMessage: _errorMessage, onRetry: _retry);
    }
    if (!isEmpty) return const SizedBox.shrink();
    return EmptyMessage(
      icon: Icons.note_add_rounded,
      title: _isHomeworkTab ? 'Belum ada tugas' : 'Belum ada catatan',
      message: 'Tekan tombol Tambah untuk membuat yang pertama.',
    );
  }

  Widget _buildHeader() {
    final semesterName =
        _semesters.where((s) => s.id == _course.semesterId).firstOrNull?.name ??
        '-';

    return Column(
      children: [
        DetailAppBar(
          title: 'Kembali ke Study List',
          onBack: () => Navigator.pop(context),
          onEdit: _isLoaded ? _editCourse : null,
        ),
        CourseDetailCard(course: _course, semesterName: semesterName),
        TabBar(
          controller: _tabController,
          tabs: [
            Tab(text: 'Catatan (${_notes.length})'),
            Tab(text: 'Tugas (${_homework.length})'),
          ],
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  _isHomeworkTab ? 'Daftar Tugas' : 'Daftar Catatan',
                  style: Theme.of(context).textTheme.titleLarge
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
              FilledButton.icon(
                onPressed: _isLoaded ? () => _openEntryForm() : null,
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text('Tambah'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
