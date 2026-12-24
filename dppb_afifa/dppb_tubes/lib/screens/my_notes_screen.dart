import 'package:flutter/material.dart';

import '../models/category_model.dart';
import '../models/note_model.dart';
import '../utils/date_filter.dart';
import '../utils/notes_repository.dart';
import '../utils/notifier.dart';
import '../widgets/custom_cards.dart';
import '../widgets/profile_sheet.dart';
import '../widgets/tunotes_bottom_nav.dart';

class MyNotesScreen extends StatefulWidget {
  const MyNotesScreen({super.key});

  @override
  State<MyNotesScreen> createState() => _MyNotesScreenState();
}

class _MyNotesScreenState extends State<MyNotesScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String _selectedCategoryFilter = 'Courses';
  String _selectedDateFilter = 'All Dates';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openUploadNotes() async {
    final result = await Navigator.pushNamed(context, '/upload-notes');
    if (!mounted) return;
    if (result is Note) {
      setState(() {});
      showAppSnackBar(
        context,
        'Catatan dikelompokkan ke kategori "${result.displayCategory}"!',
        backgroundColor: Colors.green.shade700,
      );
    }
  }

  // Pop-up form tambah category. Kategori bawaan "TuNotes" tersedia sebagai
  // pilihan cepat, dan user tetap bisa mengetik nama kategori baru.
  Future<void> _openAddCategoryDialog() async {
    final controller = TextEditingController();
    final defaultOptions = <String>[
      NotesRepository.systemCategoryName,
      ...NotesRepository.defaultCategories.where(
        (cat) => cat != NotesRepository.systemCategoryName,
      ),
    ];

    final inputName = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
              title: const Text(
                'Tambah Category',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Pilih category bawaan atau ketik nama category baru.',
                      style: TextStyle(fontSize: 13, color: Color(0xFF64748B)),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: defaultOptions
                          .map(
                            (cat) => ActionChip(
                              label: Text(cat),
                              backgroundColor: const Color(0xFFF1F5F9),
                              side: const BorderSide(color: Color(0xFFE2E8F0)),
                              labelStyle: const TextStyle(
                                fontSize: 12,
                                color: Color(0xFF334155),
                              ),
                              onPressed: () {
                                setDialogState(() => controller.text = cat);
                              },
                            ),
                          )
                          .toList(),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: controller,
                      autofocus: true,
                      textCapitalization: TextCapitalization.words,
                      decoration: InputDecoration(
                        hintText: 'Nama category',
                        hintStyle: const TextStyle(
                          fontSize: 13.5,
                          color: Color(0xFF94A3B8),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 13,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: const BorderSide(
                            color: Color(0xFFE2E8F0),
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: const BorderSide(
                            color: Color(0xFF3B82F6),
                            width: 1.5,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Batal'),
                ),
                ElevatedButton(
                  onPressed: () =>
                      Navigator.pop(dialogContext, controller.text),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF3B82F6),
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Tambah'),
                ),
              ],
            );
          },
        );
      },
    );

    controller.dispose();
    if (!mounted || inputName == null) return;

    final trimmed = inputName.trim();
    if (trimmed.isEmpty) {
      showAppSnackBar(
        context,
        'Nama category wajib diisi!',
        backgroundColor: Colors.red.shade700,
      );
      return;
    }

    final existing = NotesRepository.findCategory(trimmed);
    final category = NotesRepository.addCategory(trimmed);
    setState(() {});

    showAppSnackBar(
      context,
      existing == null
          ? 'Category "${category.name}" berhasil ditambahkan!'
          : 'Category "${category.name}" sudah ada.',
      backgroundColor: existing == null
          ? Colors.green.shade700
          : const Color(0xFF2563EB),
    );
  }

  Future<void> _openCategoryDetail(NoteCategory category) async {
    await Navigator.pushNamed(
      context,
      '/detail-my-notes',
      arguments: category.name,
    );
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final allCategories = NotesRepository.categories;

    final dateFilterOptions = NoteDateFilter.optionsForDates(
      allCategories.map((category) => category.createdAt),
    );
    final activeDateFilter = dateFilterOptions.contains(_selectedDateFilter)
        ? _selectedDateFilter
        : NoteDateFilter.allLabel;

    final categoryNames = allCategories
        .map((category) => category.name)
        .toList();

    final filteredCategories = allCategories.where((category) {
      final matchesDate = NoteDateFilter.matches(
        category.createdAt,
        activeDateFilter,
      );
      final categoryNotes = NotesRepository.notesInCategory(category.name);
      final query = _searchQuery.toLowerCase();
      final matchesSearch =
          category.name.toLowerCase().contains(query) ||
          categoryNotes.any(
            (note) => note.displayTitle.toLowerCase().contains(query),
          );
      final matchesDropdown =
          _selectedCategoryFilter == 'Courses' ||
          category.name == _selectedCategoryFilter;

      return matchesDate && matchesSearch && matchesDropdown;
    }).toList();

    final appBar = AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      automaticallyImplyLeading: false,
      title: const Text(
        'My Notes',
        style: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: Color(0xFF0F172A),
        ),
      ),
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 16),
          child: GestureDetector(
            onTap: _openAddCategoryDialog,
            child: Container(
              width: 38,
              height: 38,
              decoration: const BoxDecoration(
                color: Color(0xFF3B82F6),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.add, color: Colors.white, size: 22),
            ),
          ),
        ),
      ],
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 600;

        final body = SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Atur, buat, dan kelola catatan kuliahmu dengan lebih visual dan fleksibel.',
                style: TextStyle(
                  fontSize: 13.5,
                  height: 1.4,
                  color: Color(0xFF334155),
                ),
              ),
              const SizedBox(height: 16),

              // Baris Dropdown Filter (Courses & All Dates)
              Row(
                children: [
                  Expanded(
                    child: _buildDropdownContainer(
                      value: _selectedCategoryFilter,
                      items: ['Courses', ...categoryNames],
                      onChanged: (val) {
                        if (val != null) {
                          setState(() => _selectedCategoryFilter = val);
                        }
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildDropdownContainer(
                      value: activeDateFilter,
                      items: dateFilterOptions,
                      onChanged: (val) {
                        if (val != null) {
                          setState(() => _selectedDateFilter = val);
                        }
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Search Bar "Cari catatan..."
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: TextField(
                  controller: _searchController,
                  onChanged: (v) => setState(() => _searchQuery = v),
                  decoration: const InputDecoration(
                    hintText: 'Cari catatan...',
                    hintStyle: TextStyle(
                      fontSize: 14,
                      color: Color(0xFF94A3B8),
                    ),
                    prefixIcon: Icon(
                      Icons.search_rounded,
                      color: Color(0xFF94A3B8),
                    ),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Daftar Category Cards
              if (filteredCategories.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 40),
                  child: Center(
                    child: Text('Belum ada kategori catatan ditemukan.'),
                  ),
                )
              else if (isWide)
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  // Tinggi tile tetap 201 (185 kartu + 16 margin) agar
                  // kartu tidak terjepit pada lebar 600-700 px.
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 520,
                    mainAxisExtent: 201,
                    crossAxisSpacing: 14,
                    mainAxisSpacing: 0,
                  ),
                  itemCount: filteredCategories.length,
                  itemBuilder: (context, index) {
                    final category = filteredCategories[index];
                    return CategoryBannerCard(
                      category: category,
                      onTap: () => _openCategoryDetail(category),
                    );
                  },
                )
              else
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: filteredCategories.length,
                  itemBuilder: (context, index) {
                    final category = filteredCategories[index];
                    return CategoryBannerCard(
                      category: category,
                      onTap: () => _openCategoryDetail(category),
                    );
                  },
                ),
            ],
          ),
        );

        if (isWide) {
          return Scaffold(
            backgroundColor: const Color(0xFFF8FAFC),
            body: Row(
              children: [
                NavigationRail(
                  selectedIndex: 1,
                  onDestinationSelected: (index) => handleMainNavTap(
                    context,
                    currentIndex: 1,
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
                    onPressed: _openUploadNotes,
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
                Expanded(
                  child: Scaffold(
                    backgroundColor: const Color(0xFFF8FAFC),
                    appBar: appBar,
                    body: body,
                  ),
                ),
              ],
            ),
          );
        }

        return Scaffold(
          backgroundColor: const Color(0xFFF8FAFC),
          appBar: appBar,
          body: body,
          bottomNavigationBar: TuNotesBottomNav(
            currentIndex: 1,
            onTap: (index) => handleMainNavTap(
              context,
              currentIndex: 1,
              targetIndex: index,
              onRefresh: () {
                if (mounted) setState(() {});
              },
            ),
            onUploadTap: _openUploadNotes,
          ),
        );
      },
    );
  }

  Widget _buildDropdownContainer({
    required String value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: items.contains(value) ? value : items.first,
          isExpanded: true,
          icon: const Icon(Icons.keyboard_arrow_down_rounded, size: 20),
          style: const TextStyle(fontSize: 13.5, color: Color(0xFF1E293B)),
          items: items
              .map(
                (item) => DropdownMenuItem(
                  value: item,
                  child: Text(item, overflow: TextOverflow.ellipsis),
                ),
              )
              .toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }
}
