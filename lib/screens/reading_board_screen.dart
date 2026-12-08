import 'package:flutter/material.dart';
import '../models/reading.dart';
import '../utils/notifier.dart';
import '../utils/reading_data.dart';
import '../widgets/profile_sheet.dart';
import '../widgets/reading_card.dart';
import '../widgets/status_tab.dart';
import '../widgets/tunotes_bottom_nav.dart';

class ReadingBoardScreen extends StatefulWidget {
  const ReadingBoardScreen({super.key});

  @override
  State<ReadingBoardScreen> createState() => _ReadingBoardScreenState();
}

class _ReadingBoardScreenState extends State<ReadingBoardScreen> {
  static const String allCourses = 'Semua Mata Kuliah';

  final TextEditingController _searchController = TextEditingController();

  String _selectedStatus = 'Semua';
  String _selectedCourse = allCourses;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  int get _completedCount =>
      readingList.where((reading) => reading.status == 'Selesai').length;

  int get _inProgressCount =>
      readingList.where((reading) => reading.status == 'Sedang Dibaca').length;

  int get _unreadCount =>
      readingList.where((reading) => reading.status == 'Belum Dibaca').length;

  int get _averageProgress {
    if (readingList.isEmpty) return 0;
    final total = readingList.fold<int>(
      0,
      (sum, reading) => sum + reading.progress,
    );
    return (total / readingList.length).round();
  }

  List<Reading> get _filteredReadings {
    final query = _searchController.text.trim().toLowerCase();
    final courses = readingList.map((reading) => reading.course).toSet();
    final activeCourse =
        courses.contains(_selectedCourse) ? _selectedCourse : allCourses;

    return readingList.where((reading) {
      final matchStatus =
          _selectedStatus == 'Semua' || reading.status == _selectedStatus;
      final matchCourse =
          activeCourse == allCourses || reading.course == activeCourse;
      final matchQuery = query.isEmpty ||
          reading.noteTitle.toLowerCase().contains(query) ||
          reading.course.toLowerCase().contains(query) ||
          reading.category.toLowerCase().contains(query) ||
          reading.lecturer.toLowerCase().contains(query);
      return matchStatus && matchCourse && matchQuery;
    }).toList();
  }

  Future<void> _addNotes() async {
    final result = await Navigator.pushNamed<List<Reading>>(
      context,
      '/reading-form',
    );
    if (!mounted || result == null || result.isEmpty) return;

    setState(() {
      readingList.addAll(result);
    });
    _showMessage(
      '${result.length} catatan ditambahkan ke Notes Read.',
      backgroundColor: const Color(0xFF16A34A),
    );
  }

  Future<void> _openDetail(Reading reading) async {
    await Navigator.pushNamed(
      context,
      '/reading-detail',
      arguments: reading,
    );
    if (mounted) setState(() {});
  }

  void _showMessage(String message, {Color? backgroundColor}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: backgroundColor,
        ),
      );
  }

  Future<void> _showProgressSheet(Reading reading) async {
    double draft = reading.progress.toDouble();

    final result = await showModalBottomSheet<double>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      constraints: const BoxConstraints(maxWidth: 520),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            final int value = draft.round();
            final String status = statusForProgress(value);
            final Color statusColor = _statusColor(status);

            return SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 36,
                        height: 4,
                        decoration: BoxDecoration(
                          color: const Color(0xFFCBD5E1),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    const Text(
                      'Ubah Progress Bacaan',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      reading.noteTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        color: Color(0xFF64748B),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Center(
                      child: Text(
                        '$value%',
                        style: const TextStyle(
                          fontSize: 40,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF0F172A),
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: statusColor.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          status,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: statusColor,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    SliderTheme(
                      data: SliderTheme.of(context).copyWith(
                        activeTrackColor: statusColor,
                        thumbColor: statusColor,
                        overlayColor: statusColor.withValues(alpha: 0.15),
                        inactiveTrackColor: const Color(0xFFF1F5F9),
                        trackHeight: 6,
                      ),
                      child: Slider(
                        value: draft,
                        min: 0,
                        max: 100,
                        divisions: 20,
                        label: '$value%',
                        onChanged: (newValue) {
                          setSheetState(() => draft = newValue);
                        },
                      ),
                    ),
                    const SizedBox(height: 4),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final preset in [0, 25, 50, 75, 100])
                          ChoiceChip(
                            label: Text('$preset%'),
                            selected: value == preset,
                            onSelected: (_) {
                              setSheetState(() => draft = preset.toDouble());
                            },
                            labelStyle: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: value == preset
                                  ? const Color(0xFF2563EB)
                                  : const Color(0xFF475569),
                            ),
                            selectedColor: const Color(0xFFEFF6FF),
                            backgroundColor: const Color(0xFFF8FAFC),
                            side: BorderSide(
                              color: value == preset
                                  ? const Color(0xFFBFDBFE)
                                  : const Color(0xFFE2E8F0),
                            ),
                            showCheckmark: false,
                          ),
                      ],
                    ),
                    const SizedBox(height: 22),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => Navigator.pop(sheetContext),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: const Color(0xFF475569),
                              side: const BorderSide(color: Color(0xFFE2E8F0)),
                              padding: const EdgeInsets.symmetric(vertical: 13),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            child: const Text('Batal'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: FilledButton(
                            onPressed: () =>
                                Navigator.pop(sheetContext, draft),
                            style: FilledButton.styleFrom(
                              backgroundColor: const Color(0xFF2563EB),
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 13),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            child: const Text('Simpan Progress'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );

    if (!mounted || result == null) return;

    setState(() {
      reading.progress = result.round();
      reading.status = statusForProgress(reading.progress);
    });
    _showMessage(
      'Progress "${reading.noteTitle}" diperbarui ke ${reading.progress}%.',
      backgroundColor: const Color(0xFF16A34A),
    );
  }

  Future<void> _deleteReading(Reading reading) async {
    final confirmed = await showConfirmDialog(
      context,
      title: 'Hapus dari Notes Read?',
      message:
          '"${reading.noteTitle}" akan dihapus dari daftar bacaan. Catatan aslinya tetap ada di My Notes.',
      confirmLabel: 'Hapus',
    );
    if (!confirmed || !mounted) return;

    setState(() {
      readingList.remove(reading);
    });
    _showMessage('Catatan dihapus dari Notes Read.');
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final bool isWide = constraints.maxWidth >= 600;

        final body = SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1180),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (isWide) _buildWideHeader(),
                    if (!isWide)
                      const Text(
                        'Atur, baca, dan pantau progres catatan kuliahmu dengan lebih visual.',
                        style: TextStyle(
                          fontSize: 13,
                          height: 1.4,
                          color: Color(0xFF64748B),
                        ),
                      ),
                    const SizedBox(height: 14),
                    _buildStats(),
                    const SizedBox(height: 16),
                    _buildFilters(),
                    const SizedBox(height: 14),
                    _buildReadingList(),
                  ],
                ),
              ),
            ),
          ),
        );

        if (isWide) {
          return Scaffold(
            backgroundColor: const Color(0xFFF8FAFC),
            body: Row(
              children: [
                NavigationRail(
                  selectedIndex: null,
                  onDestinationSelected: (index) => handleMainNavTap(
                    context,
                    currentIndex: -1,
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
                    onPressed: () => openUploadNoteFlow(
                      context,
                      onUploaded: () {
                        if (mounted) setState(() {});
                      },
                    ),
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
                Expanded(child: body),
              ],
            ),
          );
        }

        return Scaffold(
          backgroundColor: const Color(0xFFF8FAFC),
          appBar: AppBar(
            backgroundColor: Colors.white,
            elevation: 0,
            leading: const BackButton(color: Color(0xFF0F172A)),
            title: const Text(
              'Notes Read',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF0F172A),
              ),
            ),
            actions: [
              IconButton(
                onPressed: () => Navigator.pushNamed(context, '/reading-stats'),
                tooltip: 'Statistik',
                icon: const Icon(
                  Icons.bar_chart_rounded,
                  color: Color(0xFF475569),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(right: 14),
                child: FilledButton.icon(
                  onPressed: _addNotes,
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: const Text('Tambah'),
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF2563EB),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    minimumSize: const Size(0, 38),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    textStyle: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
          body: body,
          bottomNavigationBar: TuNotesBottomNav(
            currentIndex: -1,
            onTap: (index) => handleMainNavTap(
              context,
              currentIndex: -1,
              targetIndex: index,
              onRefresh: () {
                if (mounted) setState(() {});
              },
            ),
            onUploadTap: () => openUploadNoteFlow(
              context,
              onUploaded: () {
                if (mounted) setState(() {});
              },
            ),
          ),
        );
      },
    );
  }

  Widget _buildWideHeader() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (Navigator.canPop(context)) ...[
          const Padding(
            padding: EdgeInsets.only(top: 2),
            child: BackButton(color: Color(0xFF0F172A)),
          ),
          const SizedBox(width: 4),
        ],
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Notes Read',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF0F172A),
                ),
              ),
              SizedBox(height: 5),
              Text(
                'Atur, baca, dan pantau progres catatan kuliahmu dengan lebih visual.',
                style: TextStyle(
                  fontSize: 13.5,
                  height: 1.4,
                  color: Color(0xFF64748B),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        OutlinedButton.icon(
          onPressed: () => Navigator.pushNamed(context, '/reading-stats'),
          icon: const Icon(Icons.bar_chart_rounded, size: 18),
          label: const Text('Statistik'),
          style: OutlinedButton.styleFrom(
            foregroundColor: const Color(0xFF475569),
            side: const BorderSide(color: Color(0xFFE2E8F0)),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            textStyle: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(width: 10),
        FilledButton.icon(
          onPressed: _addNotes,
          icon: const Icon(Icons.add_rounded, size: 18),
          label: const Text('Tambah Notes'),
          style: FilledButton.styleFrom(
            backgroundColor: const Color(0xFF2563EB),
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            textStyle: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStats() {
    final items = [
      _StatData(
        label: 'Total Catatan',
        value: '${readingList.length}',
        icon: Icons.menu_book_rounded,
        iconColor: const Color(0xFF2563EB),
        iconBg: const Color(0xFFEFF6FF),
      ),
      _StatData(
        label: 'Belum Dibaca',
        value: '$_unreadCount',
        icon: Icons.bookmark_border_rounded,
        iconColor: const Color(0xFF64748B),
        iconBg: const Color(0xFFF1F5F9),
      ),
      _StatData(
        label: 'Sedang Dibaca',
        value: '$_inProgressCount',
        icon: Icons.auto_stories_rounded,
        iconColor: const Color(0xFFD97706),
        iconBg: const Color(0xFFFEF3C7),
      ),
      _StatData(
        label: 'Selesai · Rata-rata $_averageProgress%',
        value: '$_completedCount',
        icon: Icons.check_circle_rounded,
        iconColor: const Color(0xFF16A34A),
        iconBg: const Color(0xFFDCFCE7),
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final int columns = constraints.maxWidth >= 900 ? 4 : 2;
        final double width =
            (constraints.maxWidth - (columns - 1) * 10) / columns;
        return Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final item in items)
              SizedBox(width: width, child: _StatTile(data: item)),
          ],
        );
      },
    );
  }

  Widget _buildFilters() {
    final courses = readingList.map((reading) => reading.course).toSet();
    final activeCourse =
        courses.contains(_selectedCourse) ? _selectedCourse : allCourses;

    final searchField = Container(
      height: 44,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: TextField(
        controller: _searchController,
        onChanged: (_) => setState(() {}),
        decoration: const InputDecoration(
          hintText: 'Cari catatan bacaan...',
          hintStyle: TextStyle(fontSize: 13, color: Color(0xFF94A3B8)),
          prefixIcon: Icon(
            Icons.search_rounded,
            size: 20,
            color: Color(0xFF94A3B8),
          ),
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(vertical: 12),
        ),
      ),
    );

    final courseDropdown = Container(
      height: 44,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: activeCourse,
          isExpanded: true,
          icon: const Icon(
            Icons.keyboard_arrow_down_rounded,
            color: Color(0xFF64748B),
            size: 20,
          ),
          style: const TextStyle(fontSize: 13, color: Color(0xFF1E293B)),
          items: [
            const DropdownMenuItem(
              value: allCourses,
              child: Text(allCourses),
            ),
            ...courses.map(
              (course) => DropdownMenuItem(
                value: course,
                child: Text(course, overflow: TextOverflow.ellipsis),
              ),
            ),
          ],
          onChanged: (value) {
            setState(() => _selectedCourse = value ?? allCourses);
          },
        ),
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth < 620) {
              return Column(
                children: [
                  searchField,
                  const SizedBox(height: 10),
                  courseDropdown,
                ],
              );
            }
            return Row(
              children: [
                Expanded(child: searchField),
                const SizedBox(width: 10),
                SizedBox(width: 240, child: courseDropdown),
              ],
            );
          },
        ),
        const SizedBox(height: 12),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final status in const [
                'Semua',
                'Belum Dibaca',
                'Sedang Dibaca',
                'Selesai',
              ]) ...[
                StatusTab(
                  label: status,
                  selected: _selectedStatus == status,
                  onTap: () => setState(() => _selectedStatus = status),
                ),
                const SizedBox(width: 8),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildReadingList() {
    final readings = _filteredReadings;

    if (readings.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 44, horizontal: 24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Column(
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: const BoxDecoration(
                color: Color(0xFFEFF6FF),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.menu_book_rounded,
                color: Color(0xFF2563EB),
                size: 28,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              readingList.isEmpty
                  ? 'Belum ada catatan untuk dibaca'
                  : 'Catatan tidak ditemukan',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: Color(0xFF0F172A),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              readingList.isEmpty
                  ? 'Tambahkan catatan yang sudah kamu buat di My Notes untuk mulai membaca.'
                  : 'Coba ubah kata kunci pencarian atau filter status.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12.5,
                height: 1.4,
                color: Color(0xFF64748B),
              ),
            ),
            if (readingList.isEmpty) ...[
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: _addNotes,
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text('Tambah Catatan'),
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF2563EB),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ],
          ],
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final bool isWide = constraints.maxWidth >= 600;

        Widget buildCard(Reading reading) {
          return ReadingCard(
            reading: reading,
            onDetail: () => _openDetail(reading),
            onProgress: () => _showProgressSheet(reading),
            onDelete: () => _deleteReading(reading),
          );
        }

        if (isWide) {
          return GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: EdgeInsets.zero,
            itemCount: readings.length,
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 430,
              mainAxisExtent: 224,
              crossAxisSpacing: 12,
              mainAxisSpacing: 0,
            ),
            itemBuilder: (context, index) => buildCard(readings[index]),
          );
        }

        return ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          itemCount: readings.length,
          itemBuilder: (context, index) => buildCard(readings[index]),
        );
      },
    );
  }
}

Color _statusColor(String status) {
  switch (status) {
    case 'Selesai':
      return const Color(0xFF10B981);
    case 'Sedang Dibaca':
      return const Color(0xFFF59E0B);
    default:
      return const Color(0xFF2563EB);
  }
}

class _StatData {
  final String label;
  final String value;
  final IconData icon;
  final Color iconColor;
  final Color iconBg;

  const _StatData({
    required this.label,
    required this.value,
    required this.icon,
    required this.iconColor,
    required this.iconBg,
  });
}

class _StatTile extends StatelessWidget {
  final _StatData data;

  const _StatTile({required this.data});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: data.iconBg,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(data.icon, size: 20, color: data.iconColor),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  data.value,
                  style: const TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF0F172A),
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  data.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFF64748B),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
