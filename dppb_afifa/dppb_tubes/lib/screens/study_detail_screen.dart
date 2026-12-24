import 'package:flutter/material.dart';
import '../models/tunotes_models.dart';
import '../theme/app_theme.dart';
import '../utils/study_list_repository.dart';
import '../widgets/detail/course_detail_card.dart';
import '../widgets/detail/detail_app_bar.dart';
import '../widgets/detail/note_list_section.dart';
import '../widgets/detail/segmented_tab_toggle.dart';

class StudyDetailScreen extends StatefulWidget {
  final CourseItem initialCourse;

  const StudyDetailScreen({super.key, required this.initialCourse});

  @override
  State<StudyDetailScreen> createState() => _StudyDetailScreenState();
}

class _StudyDetailScreenState extends State<StudyDetailScreen> {
  int _selectedTab = 0; // 0 = Notes, 1 = Homework

  CourseItem get _course =>
      StudyListRepository.findCourseById(widget.initialCourse.id) ??
      widget.initialCourse;

  List<CourseNote> get _visibleNotes {
    final isHomeworkTab = _selectedTab == 1;
    return _course.notes.where((n) => n.isHomework == isHomeworkTab).toList();
  }

  Future<void> _editCourse(CourseItem course) async {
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
          content: Text('Info "${result.name}" diperbarui'),
          backgroundColor: kPrimary,
        ),
      );
    }
  }

  Future<void> _addNote(CourseItem course) async {
    final result = await Navigator.pushNamed(
      context,
      '/study-form',
      arguments: FormArgs(
        mode: FormMode.add,
        course: course,
        isHomework: _selectedTab == 1,
      ),
    );
    if (!mounted) return;
    if (result is CourseNote) {
      setState(() {
        StudyListRepository.addNoteToCourse(course.id, result);
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Catatan "${result.title}" ditambahkan'),
          backgroundColor: kSuccess,
        ),
      );
    }
  }

  Future<void> _editNote(CourseItem course, CourseNote note) async {
    final result = await Navigator.pushNamed(
      context,
      '/study-form',
      arguments: FormArgs(
        mode: FormMode.edit,
        course: course,
        note: note,
        isHomework: note.isHomework,
      ),
    );
    if (!mounted) return;
    if (result is CourseNote) {
      setState(() {
        StudyListRepository.updateNoteInCourse(course.id, result);
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Catatan "${result.title}" diperbarui'),
          backgroundColor: kPrimary,
        ),
      );
    }
  }

  void _showNoteBottomSheet(CourseItem course, CourseNote note) {
    final textTheme = Theme.of(context).textTheme;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => Container(
        decoration: const BoxDecoration(
          color: kSurface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: kTextSecondary.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                note.title,
                style: textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: kTextPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(
                    Icons.calendar_today_rounded,
                    size: 16,
                    color: kTextSecondary,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    note.date,
                    style: textTheme.bodyMedium?.copyWith(
                      color: kTextSecondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.pop(sheetContext);
                        _editNote(course, note);
                      },
                      icon: const Icon(Icons.edit_rounded, size: 18),
                      label: const Text('Edit'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () {
                        Navigator.pop(sheetContext);
                        _confirmDeleteNote(course, note);
                      },
                      icon: const Icon(Icons.delete_outline_rounded, size: 18),
                      label: const Text('Hapus'),
                      style: FilledButton.styleFrom(
                        backgroundColor: kError,
                        foregroundColor: kOnPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _confirmDeleteNote(CourseItem course, CourseNote note) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus Catatan'),
        content: Text('Yakin ingin menghapus "${note.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              setState(() {
                StudyListRepository.deleteNoteFromCourse(course.id, note.id);
              });
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(
                  SnackBar(
                    content: Text('Catatan "${note.title}" dihapus'),
                    backgroundColor: kError,
                    action: SnackBarAction(
                      label: 'BATAL',
                      textColor: kOnPrimary,
                      onPressed: () {
                        if (!mounted) return;
                        setState(() {
                          StudyListRepository.addNoteToCourse(course.id, note);
                        });
                      },
                    ),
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
    final course = _course;
    final textTheme = Theme.of(context).textTheme;
    final visibleNotes = _visibleNotes;

    return Scaffold(
      backgroundColor: kBackground,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: DetailAppBar(
                title: 'Back to Study List',
                onBack: () => Navigator.pop(context),
                onEdit: () => _editCourse(course),
              ),
            ),
            SliverToBoxAdapter(
              child: CourseDetailCard(course: course),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: SegmentedTabToggle(
                  selectedIndex: _selectedTab,
                  onChanged: (index) {
                    setState(() {
                      _selectedTab = index;
                    });
                  },
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      _selectedTab == 0 ? 'Course Notes' : 'Homework',
                      style: textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: kTextPrimary,
                      ),
                    ),
                    FilledButton.icon(
                      onPressed: () => _addNote(course),
                      icon: const Icon(Icons.add_rounded, size: 18),
                      label: Text(_selectedTab == 0 ? 'Add Note' : 'Add Task'),
                      style: FilledButton.styleFrom(
                        backgroundColor: kPrimary,
                        foregroundColor: kOnPrimary,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        textStyle: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              sliver: NoteListSection(
                notes: visibleNotes,
                onNoteTap: (note) => _showNoteBottomSheet(course, note),
                onNoteDelete: (note) => _confirmDeleteNote(course, note),
                onNoteEdit: (note) => _editNote(course, note),
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 32)),
          ],
        ),
      ),
    );
  }
}
