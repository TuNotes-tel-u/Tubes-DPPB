import 'package:flutter/material.dart';
import '../models/note_model.dart';
import '../utils/notes_repository.dart';
import '../utils/notifier.dart';
import '../widgets/custom_cards.dart';
import '../widgets/profile_sheet.dart';
import '../widgets/tunotes_bottom_nav.dart';

// Halaman utama (Dashboard) aplikasi TuNotes
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  int _selectedTabIndex = 0; // 0: Terbaru, 1: Populer, 2: Rekomendasi AI

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // Membuka alur unggah catatan lalu refresh dashboard setelah selesai
  Future<void> _openUploadNotes() async {
    await openUploadNoteFlow(
      context,
      onUploaded: () {
        if (mounted) setState(() {});
      },
    );
  }

  // Menangani perpindahan menu navigasi bawah / samping
  Future<void> _handleBottomNavTap(int index) async {
    await handleMainNavTap(
      context,
      currentIndex: 0,
      targetIndex: index,
      onRefresh: () {
        if (mounted) setState(() {});
      },
    );
  }

  // Filter catatan berdasarkan kata kunci pencarian dan tab yang aktif
  List<Note> get _filteredNotes {
    final activeNotes =
        NotesRepository.notes.where((n) => n.status == 'active').toList();

    List<Note> searched = activeNotes.where((n) {
      final q = _searchQuery.toLowerCase();
      return n.displayTitle.toLowerCase().contains(q) ||
          n.courseName.toLowerCase().contains(q) ||
          (n.lecturerName ?? '').toLowerCase().contains(q);
    }).toList();

    if (_selectedTabIndex == 1) {
      searched.sort((a, b) => b.downloadsCount.compareTo(a.downloadsCount));
    } else if (_selectedTabIndex == 2) {
      searched.sort((a, b) => b.avgRating.compareTo(a.avgRating));
    }
    return searched;
  }

  @override
  Widget build(BuildContext context) {
    final userName = NotesRepository.currentUser.name;

    // Metrik ringkasan dihitung dari data catatan aktif
    final activeNotes =
        NotesRepository.notes.where((n) => n.status == 'active').toList();
    final totalCourses =
        activeNotes.map((n) => n.courseName.trim().toLowerCase()).toSet().length;
    final totalNotes = activeNotes.length;
    final totalRead =
        activeNotes.fold<int>(0, (sum, note) => sum + note.viewCount);
    final displayedNotes = _filteredNotes;

    return LayoutBuilder(
      builder: (context, constraints) {
        final bool isWideScreen = constraints.maxWidth >= 600;

        final mainBody = SafeArea(
          child: Column(
            children: [
              // Bagian atas: logo, kolom pencarian, dan tombol notifikasi
              Container(
                color: Colors.white,
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                child: Row(
                  children: [
                    const Icon(
                      Icons.school_rounded,
                      color: Color(0xFF2563EB),
                      size: 28,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Container(
                        height: 42,
                        decoration: BoxDecoration(
                          color: const Color(0xFFF1F5F9),
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: TextField(
                          controller: _searchController,
                          onChanged: (v) => setState(() => _searchQuery = v),
                          decoration: const InputDecoration(
                            hintText: 'Cari catatan, mata kuliah...',
                            hintStyle: TextStyle(
                              fontSize: 13,
                              color: Color(0xFF94A3B8),
                            ),
                            prefixIcon: Icon(
                              Icons.search_rounded,
                              color: Color(0xFF94A3B8),
                              size: 20,
                            ),
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.symmetric(vertical: 10),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    IconButton(
                      icon: const Icon(
                        Icons.notifications_none_rounded,
                        color: Color(0xFF334155),
                      ),
                      onPressed: () {
                        showModalBottomSheet(
                          context: context,
                          shape: const RoundedRectangleBorder(
                            borderRadius: BorderRadius.vertical(
                              top: Radius.circular(20),
                            ),
                          ),
                          builder: (_) => const Padding(
                            padding: EdgeInsets.all(24),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Notifikasi TuNotes',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                SizedBox(height: 12),
                                ListTile(
                                  contentPadding: EdgeInsets.zero,
                                  leading: Icon(
                                    Icons.check_circle,
                                    color: Colors.green,
                                  ),
                                  title: Text('Sinkronisasi catatan aktif'),
                                  subtitle: Text(
                                    'Semua catatan tersimpan di kategori masing-masing.',
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),

              // Konten utama yang bisa di-scroll
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Kartu sapaan pengguna
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF2563EB), Color(0xFF3B82F6)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Halo, $userName!',
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 6),
                            const Text(
                              'Siap belajar lebih cerdas hari ini?',
                              style: TextStyle(
                                fontSize: 14,
                                color: Color(0xFFDBEAFE),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // 3 kartu ringkasan angka
                      Row(
                        children: [
                          Expanded(
                            child: _buildMetricCard(
                              icon: Icons.assignment_outlined,
                              iconBg: const Color(0xFFDCFCE7),
                              iconColor: const Color(0xFF16A34A),
                              value: '$totalCourses',
                              label: 'Total Mata Kuliah',
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _buildMetricCard(
                              icon: Icons.workspace_premium_outlined,
                              iconBg: const Color(0xFFFEF3C7),
                              iconColor: const Color(0xFFD97706),
                              value: '$totalNotes',
                              label: 'Total Catatan',
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _buildMetricCard(
                              icon: Icons.menu_book_outlined,
                              iconBg: const Color(0xFFDBEAFE),
                              iconColor: const Color(0xFF2563EB),
                              value: '$totalRead',
                              label: 'Catatan Dibaca',
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Kartu pintasan fitur aplikasi (Notes AI, Notes Read, Favorit)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: const Color(0xFFE2E8F0)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Fitur Aplikasi',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF0F172A),
                              ),
                            ),
                            const SizedBox(height: 14),
                            // Expanded membuat ketiga pintasan selalu muat tanpa overflow
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: _buildFeatureShortcut(
                                    icon: Icons.smart_toy_rounded,
                                    label: 'Notes AI',
                                    onTap: () => showAppSnackBar(
                                      context,
                                      'Membuka ringkasan cerdas Notes AI',
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: _buildFeatureShortcut(
                                    icon: Icons.folder_rounded,
                                    label: 'Notes Read',
                                    // Syarat PDF (Navigasi): pindah ke halaman Notes Read
                                    onTap: () async {
                                      await Navigator.pushNamed(
                                          context, '/notes-read');
                                      if (mounted) setState(() {});
                                    },
                                  ),
                                ),
                                Expanded(
                                  child: _buildFeatureShortcut(
                                    icon: Icons.favorite_rounded,
                                    label: 'Favorit',
                                    // Syarat PDF (Navigasi): pindah ke halaman Favorit (/favorites)
                                    onTap: () async {
                                      await Navigator.pushNamed(
                                          context, '/favorites');
                                      // Refresh dashboard saat kembali jika status favorit berubah
                                      if (mounted) setState(() {});
                                    },
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),

                      // Tab filter catatan (Terbaru, Populer, Rekomendasi AI)
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            _buildFilterTab(0, 'Terbaru'),
                            const SizedBox(width: 20),
                            _buildFilterTab(1, 'Populer'),
                            const SizedBox(width: 20),
                            _buildFilterTab(2, 'Rekomendasi AI'),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),

                      // Daftar catatan (Grid untuk layar lebar, List untuk layar HP)
                      if (displayedNotes.isEmpty)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 32),
                          child: Center(
                            child: Text('Catatan tidak ditemukan.'),
                          ),
                        )
                      else if (isWideScreen)
                        GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          gridDelegate:
                              const SliverGridDelegateWithMaxCrossAxisExtent(
                            maxCrossAxisExtent: 460,
                            mainAxisExtent: 124,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 0,
                          ),
                          itemCount: displayedNotes.length,
                          itemBuilder: (context, index) {
                            final note = displayedNotes[index];
                            return DashboardNoteCard(
                              note: note,
                              onTap: () async {
                                await Navigator.pushNamed(
                                  context,
                                  '/detail-my-notes',
                                  arguments: note.displayCategory,
                                );
                                if (mounted) setState(() {});
                              },
                              onFavoriteToggle: () {
                                setState(() {
                                  note.isFavorite = !note.isFavorite;
                                });
                                showAppSnackBar(
                                  context,
                                  note.isFavorite
                                      ? 'Ditambahkan ke Favorit'
                                      : 'Dihapus dari Favorit',
                                );
                              },
                            );
                          },
                        )
                      else
                        ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: displayedNotes.length,
                          itemBuilder: (context, index) {
                            final note = displayedNotes[index];
                            return DashboardNoteCard(
                              note: note,
                              onTap: () async {
                                await Navigator.pushNamed(
                                  context,
                                  '/detail-my-notes',
                                  arguments: note.displayCategory,
                                );
                                if (mounted) setState(() {});
                              },
                              onFavoriteToggle: () {
                                setState(() {
                                  note.isFavorite = !note.isFavorite;
                                });
                                showAppSnackBar(
                                  context,
                                  note.isFavorite
                                      ? 'Ditambahkan ke Favorit'
                                      : 'Dihapus dari Favorit',
                                );
                              },
                            );
                          },
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );

        // Tampilan layar lebar memakai NavigationRail di sisi kiri
        if (isWideScreen) {
          return Scaffold(
            backgroundColor: const Color(0xFFF8FAFC),
            body: Row(
              children: [
                NavigationRail(
                  selectedIndex: 0,
                  onDestinationSelected: _handleBottomNavTap,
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
                Expanded(child: mainBody),
              ],
            ),
          );
        }

        // Tampilan HP memakai BottomNavigationBar
        return Scaffold(
          backgroundColor: const Color(0xFFF8FAFC),
          body: mainBody,
          bottomNavigationBar: TuNotesBottomNav(
            currentIndex: 0,
            onTap: _handleBottomNavTap,
            onUploadTap: _openUploadNotes,
          ),
        );
      },
    );
  }

  // Komponen kartu metrik ringkasan
  Widget _buildMetricCard({
    required IconData icon,
    required Color iconBg,
    required Color iconColor,
    required String value,
    required String label,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 18, color: iconColor),
          ),
          const SizedBox(height: 10),
          Text(
            value,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 11,
              color: Color(0xFF64748B),
            ),
          ),
        ],
      ),
    );
  }

  // Komponen tombol pintasan fitur di kartu "Fitur Aplikasi"
  Widget _buildFeatureShortcut({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Column(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Icon(icon, color: const Color(0xFF2563EB), size: 28),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: Color(0xFF334155),
            ),
          ),
        ],
      ),
    );
  }

  // Komponen tab filter (Terbaru / Populer / Rekomendasi AI)
  Widget _buildFilterTab(int index, String label) {
    final bool isActive = _selectedTabIndex == index;
    return GestureDetector(
      onTap: () => setState(() => _selectedTabIndex = index),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: isActive ? FontWeight.bold : FontWeight.w500,
              color: isActive
                  ? const Color(0xFF2563EB)
                  : const Color(0xFF475569),
            ),
          ),
          const SizedBox(height: 6),
          Container(
            height: 2.5,
            width: isActive ? 54 : 0,
            decoration: BoxDecoration(
              color: const Color(0xFF2563EB),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ],
      ),
    );
  }
}
