import 'dart:async';

import 'package:flutter/material.dart';

import '../models/tunotes_models.dart';
import '../services/api_client.dart';
import '../services/study_list_service.dart';
import '../theme/app_theme.dart';
import '../utils/api_error.dart';
import '../utils/notifier.dart';
import '../widgets/load_state.dart';
import '../widgets/profile_sheet.dart';
import '../widgets/study_list/progress_summary.dart';
import '../widgets/study_list/semester_group.dart';
import '../widgets/tunotes_bottom_nav.dart';

class StudyListScreen extends StatefulWidget {
  const StudyListScreen({super.key});

  @override
  State<StudyListScreen> createState() => _StudyListScreenState();
}

class _StudyListScreenState extends State<StudyListScreen> {
  // Null selama data pertama kali dimuat
  List<Semester>? _semesters;
  List<CourseItem> _courses = [];
  String? _errorMessage;
  int? _selectedSemesterId; // null = Semua Semester

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      final (semesters, courses) = await (
        StudyListService.fetchSemesters(),
        StudyListService.fetchCourses(),
      ).wait;
      if (!mounted) return;
      setState(() {
        _semesters = semesters;
        _courses = courses;
        _errorMessage = null;
      });
    } on ParallelWaitError catch (e) {
      final (semesterError, courseError) =
          e.errors as (AsyncError?, AsyncError?);
      _showLoadError((semesterError ?? courseError)!.error);
    }
  }

  void _showLoadError(Object error) {
    if (!mounted) return;
    final apiError = error is ApiException
        ? error
        : const ApiException('Data dari server tidak bisa dibaca.');
    if (_semesters == null) {
      setState(() => _errorMessage = apiError.message);
    }
    handleApiError(context, apiError);
  }

  void _retry() {
    setState(() => _errorMessage = null);
    _loadData();
  }

  /// Daftar semester yang tampil beserta mata kuliahnya.
  List<(Semester?, List<CourseItem>)> _visibleGroups() {
    final semesters = _semesters ?? [];
    final groups = <(Semester?, List<CourseItem>)>[
      for (final semester in semesters)
        if (_selectedSemesterId == null || _selectedSemesterId == semester.id)
          (
            semester,
            _courses.where((c) => c.semesterId == semester.id).toList(),
          ),
    ];
    if (_selectedSemesterId == null) {
      final ids = semesters.map((s) => s.id).toSet();
      final others = _courses
          .where((c) => !ids.contains(c.semesterId))
          .toList();
      if (others.isNotEmpty) groups.add((null, others));
    }
    return groups;
  }

  Future<void> _openCourseDetail(CourseItem course) async {
    await Navigator.pushNamed(context, '/study-detail', arguments: course);
    if (mounted) await _loadData();
  }

  Future<void> _openCourseForm({int? semesterId, CourseItem? course}) async {
    final saved = await Navigator.pushNamed(
      context,
      '/study-form',
      arguments: CourseFormArgs(
        semesters: _semesters ?? [],
        semesterId: semesterId,
        course: course,
      ),
    );
    if (!mounted || saved is! CourseItem) return;
    showAppSnackBar(
      context,
      course == null
          ? 'Mata kuliah "${saved.name}" berhasil ditambahkan.'
          : 'Mata kuliah "${saved.name}" berhasil diperbarui.',
      backgroundColor: kSuccess,
    );
    await _loadData();
  }

  Future<void> _addSemester(String name) async {
    try {
      final semester = await StudyListService.addSemester(name);
      if (!mounted) return;
      showAppSnackBar(
        context,
        'Semester "${semester.name}" berhasil ditambahkan.',
        backgroundColor: kSuccess,
      );
      await _loadData();
    } on ApiException catch (e) {
      if (mounted) handleApiError(context, e);
    }
  }

  Future<void> _deleteCourse(CourseItem course) async {
    final confirmed = await showConfirmDialog(
      context,
      title: 'Hapus Mata Kuliah?',
      message: '"${course.name}" beserta catatan dan tugasnya akan dihapus.',
      confirmLabel: 'Hapus',
    );
    if (!confirmed) return;
    try {
      await StudyListService.deleteCourse(course.id!);
      if (!mounted) return;
      showAppSnackBar(
        context,
        'Mata kuliah "${course.name}" berhasil dihapus.',
        backgroundColor: kSuccess,
      );
      await _loadData();
    } on ApiException catch (e) {
      if (mounted) handleApiError(context, e);
    }
  }

  void _showAddSemesterModal() {
    final nameController = TextEditingController();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: kSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(sheetContext).viewInsets.bottom,
          left: 24,
          right: 24,
          top: 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Tambah Semester Baru',
              style: Theme.of(sheetContext).textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.w700, color: kTextPrimary),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: nameController,
              maxLength: 50,
              decoration: InputDecoration(
                labelText: 'Nama Semester',
                hintText: 'contoh: 2026 Ganjil',
                counterText: '',
                prefixIcon: const Icon(
                  Icons.calendar_month_rounded,
                  color: kPrimary,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: kSurface,
              ),
              autofocus: true,
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(sheetContext),
                    child: const Text('Batal'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: () {
                      final name = nameController.text.trim();
                      if (name.isNotEmpty) {
                        Navigator.pop(sheetContext);
                        _addSemester(name);
                      }
                    },
                    child: const Text('Tambah'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    ).whenComplete(nameController.dispose);
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final groups = _visibleGroups();

    return LayoutBuilder(
      builder: (context, constraints) {
        final bool isWideScreen = constraints.maxWidth >= 600;

        final mainBody = SafeArea(
          child: RefreshIndicator(
            onRefresh: _loadData,
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(
                  child: Container(
                    color: kSurface,
                    padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Study List – Rencana Belajar',
                          style: textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: kTextPrimary,
                            fontSize: 22,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Kelola daftar mata kuliah per semester dan hubungkan dengan catatan kuliahmu.',
                          style: textTheme.bodyMedium?.copyWith(
                            color: kTextSecondary,
                            height: 1.4,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: Container(
                                height: 46,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                ),
                                decoration: BoxDecoration(
                                  color: kSurface,
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(color: kBorder, width: 1),
                                ),
                                child: DropdownButtonHideUnderline(
                                  child: DropdownButton<int?>(
                                    value: _selectedSemesterId,
                                    isExpanded: true,
                                    icon: const Icon(
                                      Icons.keyboard_arrow_down_rounded,
                                      color: kTextSecondary,
                                    ),
                                    style: textTheme.bodyMedium?.copyWith(
                                      color: kTextPrimary,
                                      fontWeight: FontWeight.w500,
                                    ),
                                    items: [
                                      const DropdownMenuItem<int?>(
                                        value: null,
                                        child: Text('Semua Semester'),
                                      ),
                                      ...?_semesters?.map((semester) {
                                        return DropdownMenuItem<int?>(
                                          value: semester.id,
                                          child: Text(
                                            semester.name,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        );
                                      }),
                                    ],
                                    onChanged: (value) {
                                      setState(
                                        () => _selectedSemesterId = value,
                                      );
                                    },
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            SizedBox(
                              height: 46,
                              child: FilledButton.icon(
                                onPressed: _showAddSemesterModal,
                                icon: const Icon(Icons.add_rounded, size: 18),
                                label: const Text('Semester'),
                                style: FilledButton.styleFrom(
                                  backgroundColor: kPrimary,
                                  foregroundColor: kOnPrimary,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                  ),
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
                ),
                if (_semesters == null)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: LoadingOrError(
                      errorMessage: _errorMessage,
                      onRetry: _retry,
                    ),
                  )
                else ...[
                  if (groups.isEmpty)
                    const SliverToBoxAdapter(
                      child: EmptyMessage(
                        icon: Icons.calendar_month_rounded,
                        title: 'Belum ada semester',
                        message: 'Tekan tombol Semester untuk menambahkan.',
                      ),
                    ),
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    sliver: SliverList.builder(
                      itemCount: groups.length,
                      itemBuilder: (context, index) {
                        final (semester, courses) = groups[index];
                        return SemesterGroup(
                          semesterName: semester?.name ?? 'Tanpa Semester',
                          courses: courses,
                          onCourseTap: _openCourseDetail,
                          onAddCourse: () =>
                              _openCourseForm(semesterId: semester?.id),
                          onEditCourse: (course) => _openCourseForm(
                            semesterId: course.semesterId,
                            course: course,
                          ),
                          onDeleteCourse: _deleteCourse,
                        );
                      },
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: ProgressSummary(
                      totalCourses: _courses.length,
                      completedCourses: _courses
                          .where((c) => c.isCompleted)
                          .length,
                      activeSemesters: _semesters!.length,
                    ),
                  ),
                ],
                const SliverToBoxAdapter(child: SizedBox(height: 24)),
              ],
            ),
          ),
        );

        if (isWideScreen) {
          return Scaffold(
            backgroundColor: kBackground,
            body: Row(
              children: [
                NavigationRail(
                  selectedIndex: 2,
                  onDestinationSelected: (index) => handleMainNavTap(
                    context,
                    currentIndex: 2,
                    targetIndex: index,
                    onRefresh: () {
                      if (mounted) setState(() {});
                    },
                  ),
                  labelType: NavigationRailLabelType.all,
                  leading: FloatingActionButton(
                    mini: true,
                    backgroundColor: const Color(0xFF3B82F6),
                    foregroundColor: Colors.white,
                    onPressed: () => openUploadNoteFlow(context),
                    child: const Icon(Icons.upload_rounded),
                  ),
                  destinations: const [
                    NavigationRailDestination(
                      icon: Icon(Icons.home_rounded),
                      label: Text('Home'),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.description_rounded),
                      label: Text('My Notes'),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.checklist_rounded),
                      label: Text('Study List'),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.person_rounded),
                      label: Text('Profile'),
                    ),
                  ],
                ),
                const VerticalDivider(width: 1),
                Expanded(child: mainBody),
              ],
            ),
          );
        }

        return Scaffold(
          backgroundColor: kBackground,
          body: mainBody,
          bottomNavigationBar: TuNotesBottomNav(
            currentIndex: 2,
            onTap: (index) => handleMainNavTap(
              context,
              currentIndex: 2,
              targetIndex: index,
              onRefresh: () {
                if (mounted) setState(() {});
              },
            ),
            onUploadTap: () => openUploadNoteFlow(context),
          ),
        );
      },
    );
  }
}
