import 'package:flutter/material.dart';
import '../models/note_model.dart';
import '../services/api_client.dart';
import '../services/auth_service.dart';
import '../services/profile_service.dart';
import '../services/reading_service.dart';
import '../services/study_list_service.dart';
import '../theme/app_theme.dart';
import '../utils/notes_repository.dart';
import '../utils/notifier.dart';

// Navigasi 4 tab utama (Dashboard, My Notes, Study List, Profile)
Future<void> handleMainNavTap(
  BuildContext context, {
  required int currentIndex,
  required int targetIndex,
  VoidCallback? onRefresh,
}) async {
  if (targetIndex == currentIndex) return;
  if (targetIndex == 0) Navigator.pushReplacementNamed(context, '/dashboard');
  if (targetIndex == 1) Navigator.pushReplacementNamed(context, '/my-notes');
  if (targetIndex == 2) Navigator.pushReplacementNamed(context, '/study-list');
  if (targetIndex == 3) {
    await showProfileBottomSheet(context, onRefresh: onRefresh);
  }
}

// Alur tambah catatan baru dari tombol tengah (+)
Future<void> openUploadNoteFlow(
  BuildContext context, {
  VoidCallback? onUploaded,
}) async {
  final result = await Navigator.pushNamed(context, '/upload-notes');
  if (!context.mounted || result is! Note) return;
  onUploaded?.call();
  showAppSnackBar(
    context,
    'Catatan "${result.displayTitle}" ditambahkan ke kategori ${result.displayCategory}!',
    backgroundColor: Colors.green.shade700,
  );
}

typedef _Summary = ({int courses, int readings, String avatar});

// Angka ringkasan dan foto profil. Null kalau server tidak bisa dihubungi.
Future<_Summary?> _loadSummary() async {
  try {
    final courses = await StudyListService.fetchCourses();
    final readings = await ReadingService.getAll();
    final profiles = await ProfileService.getAll();
    return (
      courses: courses.length,
      readings: readings.length,
      avatar: profiles.isEmpty ? '' : profiles.first.avatar.trim(),
    );
  } on ApiException {
    return null;
  }
}

// Pop-up bawah profil: tampilkan foto profil, ringkasan angka, shortcut, & logout
Future<void> showProfileBottomSheet(
  BuildContext context, {
  VoidCallback? onRefresh,
}) async {
  final user = NotesRepository.currentUser;
  final totalNotes =
      NotesRepository.notes.where((n) => n.status == 'active').length;
  final summary = _loadSummary();

  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: kSurface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (sheetCtx) => SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: kTextSecondary.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 18),
            // Foto profil tersinkron dengan halaman Profil Saya
            FutureBuilder(
              future: summary,
              builder: (_, snapshot) =>
                  _avatar(snapshot.data?.avatar ?? ''),
            ),
            const SizedBox(height: 12),
            Text(
              user.name,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: kTextPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              user.email,
              style: const TextStyle(fontSize: 13.5, color: kTextSecondary),
            ),
            if (user.username != null && user.username!.isNotEmpty) ...[
              const SizedBox(height: 2),
              Text(
                '@${user.username}',
                style: const TextStyle(
                  fontSize: 13,
                  color: kPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
              decoration: BoxDecoration(
                color: kBackground,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: kBorder),
              ),
              child: FutureBuilder(
                future: summary,
                builder: (_, snapshot) {
                  final data = snapshot.data;
                  return Row(
                    children: [
                      _StatPill(label: 'Catatan', value: '$totalNotes'),
                      _StatPill(
                        label: 'Mata Kuliah',
                        value: '${data?.courses ?? '-'}',
                      ),
                      _StatPill(
                        label: 'Notes Read',
                        value: '${data?.readings ?? '-'}',
                      ),
                    ],
                  );
                },
              ),
            ),
            const SizedBox(height: 14),
            _menuTile(
              icon: Icons.person_outline_rounded,
              color: kPrimary,
              title: 'Kelola Profil',
              subtitle: 'Lihat, tambah, ubah, dan hapus profil',
              onTap: () async {
                Navigator.pop(sheetCtx);
                await Navigator.pushNamed(context, '/profile');
                onRefresh?.call();
              },
            ),
            _menuTile(
              icon: Icons.menu_book_rounded,
              color: kPrimary,
              title: 'Buka Notes Read',
              subtitle: 'Kelola daftar bacaan & progres belajar',
              onTap: () async {
                Navigator.pop(sheetCtx);
                await Navigator.pushNamed(context, '/notes-read');
                onRefresh?.call();
              },
            ),
            _menuTile(
              icon: Icons.bar_chart_rounded,
              color: kPurple,
              title: 'Statistik Notes Read',
              subtitle: 'Lihat ringkasan status bacaan',
              onTap: () async {
                Navigator.pop(sheetCtx);
                await Navigator.pushNamed(context, '/reading-stats');
                onRefresh?.call();
              },
            ),
            const Divider(height: 20),
            ListTile(
              leading: const Icon(Icons.logout_rounded, color: kError),
              title: const Text(
                'Keluar (Logout)',
                style: TextStyle(fontWeight: FontWeight.w600, color: kError),
              ),
              onTap: () async {
                Navigator.pop(sheetCtx);
                final ok = await showConfirmDialog(
                  context,
                  title: 'Konfirmasi Logout',
                  message: 'Keluar dari akun ${user.name}?',
                  confirmLabel: 'Logout',
                );
                if (ok && context.mounted) {
                  await AuthService.logout();
                  if (!context.mounted) return;
                  Navigator.pushNamedAndRemoveUntil(
                    context,
                    '/login',
                    (route) => false,
                  );
                }
              },
            ),
          ],
        ),
      ),
    ),
  );
}

Widget _avatar(String url) {
  const icon = Icon(Icons.person_rounded, size: 38, color: kPrimary);
  return CircleAvatar(
    radius: 36,
    backgroundColor: kPrimaryContainer,
    child: url.isEmpty
        ? icon
        : ClipOval(
            child: Image.network(
              url,
              width: 72,
              height: 72,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => icon,
            ),
          ),
  );
}

Widget _menuTile({
  required IconData icon,
  required Color color,
  required String title,
  required String subtitle,
  required VoidCallback onTap,
}) =>
    ListTile(
      leading: Icon(icon, color: color),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text(subtitle),
      trailing: const Icon(Icons.chevron_right_rounded),
      onTap: onTap,
    );

class _StatPill extends StatelessWidget {
  final String label;
  final String value;
  const _StatPill({required this.label, required this.value});

  @override
  Widget build(BuildContext context) => Expanded(
        child: Column(
          children: [
            Text(
              value,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: kTextPrimary,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: const TextStyle(fontSize: 12, color: kTextSecondary),
            ),
          ],
        ),
      );
}
