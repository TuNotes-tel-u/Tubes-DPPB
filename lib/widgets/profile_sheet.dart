import 'package:flutter/material.dart';
import '../models/note_model.dart';
import '../services/auth_service.dart';
import '../services/study_list_service.dart';
import '../theme/app_theme.dart';
import '../utils/notes_repository.dart';
import '../utils/notifier.dart';
import '../utils/reading_data.dart';

/// Shared navigation handler for the 4 main tabs across Dashboard, My Notes, and Study List.
Future<void> handleMainNavTap(
  BuildContext context, {
  required int currentIndex,
  required int targetIndex,
  VoidCallback? onRefresh,
}) async {
  if (targetIndex == currentIndex) return;

  switch (targetIndex) {
    case 0:
      Navigator.pushReplacementNamed(context, '/dashboard');
      break;
    case 1:
      Navigator.pushReplacementNamed(context, '/my-notes');
      break;
    case 2:
      Navigator.pushReplacementNamed(context, '/study-list');
      break;
    case 3:
      await showProfileBottomSheet(context, onRefresh: onRefresh);
      break;
  }
}

/// Shared upload note handler for the center + button / rail FAB.
Future<void> openUploadNoteFlow(
  BuildContext context, {
  VoidCallback? onUploaded,
}) async {
  final result = await Navigator.pushNamed(context, '/upload-notes');
  if (!context.mounted) return;
  if (result is Note) {
    onUploaded?.call();
    showAppSnackBar(
      context,
      'Catatan "${result.displayTitle}" ditambahkan ke Dashboard & kategori ${result.displayCategory}!',
      backgroundColor: Colors.green.shade700,
    );
  }
}

/// Profile bottom sheet combining user account info, module shortcuts, and logout.
Future<void> showProfileBottomSheet(
  BuildContext context, {
  VoidCallback? onRefresh,
}) async {
  final user = NotesRepository.currentUser;
  final totalNotes =
      NotesRepository.notes.where((n) => n.status == 'active').length;
  final totalCourses = StudyListService.lastTotalCourses;
  final totalReadings = readingList.length;

  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: kSurface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (sheetContext) {
      return SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: kTextSecondary.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              const CircleAvatar(
                radius: 36,
                backgroundColor: kPrimaryContainer,
                child: Icon(
                  Icons.person_rounded,
                  size: 38,
                  color: kPrimary,
                ),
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
                style: const TextStyle(
                  fontSize: 13.5,
                  color: kTextSecondary,
                ),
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
                child: Row(
                  children: [
                    _StatPill(label: 'Catatan', value: '$totalNotes'),
                    _StatPill(label: 'Mata Kuliah', value: '$totalCourses'),
                    _StatPill(label: 'Notes Read', value: '$totalReadings'),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              ListTile(
                leading: const Icon(Icons.menu_book_rounded, color: kPrimary),
                title: const Text(
                  'Buka Notes Read',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: const Text('Kelola daftar bacaan & progres belajar'),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () async {
                  Navigator.pop(sheetContext);
                  await Navigator.pushNamed(context, '/notes-read');
                  onRefresh?.call();
                },
              ),
              ListTile(
                leading: const Icon(Icons.bar_chart_rounded, color: kPurple),
                title: const Text(
                  'Statistik Notes Read',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: const Text('Lihat ringkasan status bacaan'),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () async {
                  Navigator.pop(sheetContext);
                  await Navigator.pushNamed(context, '/reading-stats');
                  onRefresh?.call();
                },
              ),
              const Divider(height: 20),
              ListTile(
                leading: const Icon(Icons.logout_rounded, color: kError),
                title: const Text(
                  'Keluar (Logout)',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: kError,
                  ),
                ),
                onTap: () async {
                  Navigator.pop(sheetContext);
                  final confirm = await showConfirmDialog(
                    context,
                    title: 'Konfirmasi Logout',
                    message: 'Keluar dari akun ${user.name}?',
                    confirmLabel: 'Logout',
                  );
                  if (!confirm) return;
                  await AuthService.logout();
                  if (context.mounted) {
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
      );
    },
  );
}

class _StatPill extends StatelessWidget {
  final String label;
  final String value;

  const _StatPill({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Expanded(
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
            style: const TextStyle(
              fontSize: 12,
              color: kTextSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
