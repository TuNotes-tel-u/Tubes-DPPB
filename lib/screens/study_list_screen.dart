import 'package:flutter/material.dart';
import '../models/tunotes_models.dart';
import '../theme/app_theme.dart';
import '../utils/study_list_repository.dart';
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
  String? _selectedSemesterFilter; // null = Semua Semester

  List<String> get _semesterKeys => StudyListRepository.semesterKeys;

  List<String> _getFilteredSemesters() {
    if (_selectedSemesterFilter == null) {
      return _semesterKeys;
    }
    return _semesterKeys.where((s) => s == _selectedSemesterFilter).toList();
  }

  Future<void> _openCourseDetail(CourseItem course) async {
    await Navigator.pushNamed(
      context,
      '/study-detail',
      arguments: course,
    );
    if (mounted) setState(() {});
  }

  Future<void> _openAddCourse(String semesterKey) async {
    final result = await Navigator.pushNamed(
      context,
      '/study-form',
      arguments: FormArgs(
        mode: FormMode.add,
        semesterKey: semesterKey,
      ),
    );
    if (!mounted) return;
    if (result is CourseItem) {
      setState(() {
        StudyListRepository.addCourse(result);
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Mata kuliah "${result.name}" berhasil ditambahkan.'),
          backgroundColor: kSuccess,
        ),
      );
    }
  }

  Future<void> _openEditCourse(CourseItem course) async {
    final result = await Navigator.pushNamed(
      context,
      '/study-form',
      arguments: FormArgs(
        mode: FormMode.edit,
        course: course,
      ),
    );
    if (!mounted) return;
    if (result is CourseItem) {
      setState(() {
        StudyListRepository.updateCourse(result);
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Mata kuliah "${result.name}" berhasil diperbarui.'),
          backgroundColor: kPrimary,
        ),
      );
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
              style: Theme.of(sheetContext).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: kTextPrimary,
                  ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: nameController,
              decoration: InputDecoration(
                labelText: 'Nama Semester',
                hintText: 'contoh: 2026 Ganjil',
                prefixIcon:
                    const Icon(Icons.calendar_month_rounded, color: kPrimary),
                border:
                    OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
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
                        setState(() {
                          StudyListRepository.addSemester(name);
                          _selectedSemesterFilter = name;
                        });
                        Navigator.pop(sheetContext);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content:
                                Text('Semester "$name" berhasil ditambahkan.'),
                            backgroundColor: kSuccess,
                          ),
                        );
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

  void _confirmDeleteCourse(CourseItem course) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus Mata Kuliah?'),
        content: Text(
          '"${course.name}" akan dihapus dari ${course.semester}.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () {
              setState(() {
                StudyListRepository.deleteCourse(course);
              });
              Navigator.pop(dialogContext);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content:
                      Text('Mata kuliah "${course.name}" berhasil dihapus.'),
                  backgroundColor: kError,
                ),
              );
            },
            style: FilledButton.styleFrom(backgroundColor: kError),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final filteredSemesters = _getFilteredSemesters();

    return LayoutBuilder(
      builder: (context, constraints) {
        final bool isWideScreen = constraints.maxWidth >= 600;

        final mainBody = SafeArea(
          child: CustomScrollView(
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
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 12),
                              decoration: BoxDecoration(
                                color: kSurface,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: kBorder, width: 1),
                              ),
                              child: DropdownButtonHideUnderline(
                                child: DropdownButton<String>(
                                  value: _selectedSemesterFilter ?? '',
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
                                    const DropdownMenuItem<String>(
                                      value: '',
                                      child: Text('Semua Semester'),
                                    ),
                                    ..._semesterKeys.map((semester) {
                                      return DropdownMenuItem<String>(
                                        value: semester,
                                        child: Text(
                                          semester,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      );
                                    }),
                                  ],
                                  onChanged: (value) {
                                    setState(() {
                                      _selectedSemesterFilter =
                                          (value == null || value.isEmpty)
                                              ? null
                                              : value;
                                    });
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
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 14),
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
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                sliver: SliverList.builder(
                  itemCount: filteredSemesters.length,
                  itemBuilder: (context, index) {
                    final semesterKey = filteredSemesters[index];
                    final courses =
                        StudyListRepository.coursesBySemester[semesterKey] ??
                            [];
                    return SemesterGroup(
                      semesterName: semesterKey,
                      courses: courses,
                      onCourseTap: _openCourseDetail,
                      onAddCourse: () => _openAddCourse(semesterKey),
                      onEditCourse: _openEditCourse,
                      onDeleteCourse: _confirmDeleteCourse,
                    );
                  },
                ),
              ),
              SliverToBoxAdapter(
                child: ProgressSummary(
                  totalCourses: StudyListRepository.totalCourses,
                  totalNotes: StudyListRepository.totalNotes,
                  activeSemesters: StudyListRepository.activeSemesters,
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 24)),
            ],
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
