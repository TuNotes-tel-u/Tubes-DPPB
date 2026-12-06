import 'package:flutter/material.dart';
import '../models/category_model.dart';
import '../models/note_model.dart';

/// Kartu Catatan pada Halaman Dashboard
class DashboardNoteCard extends StatelessWidget {
  final Note note;
  final VoidCallback onTap;
  final VoidCallback onFavoriteToggle;

  const DashboardNoteCard({
    super.key,
    required this.note,
    required this.onTap,
    required this.onFavoriteToggle,
  });

  @override
  Widget build(BuildContext context) {
    final style = _getVisualStyle(note.fileType);

    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: note.isFavorite
              ? const Color(0xFF8B5CF6)
              : const Color(0xFFE2E8F0),
          width: note.isFavorite ? 1.5 : 1,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Kotak Ikon Pastel Kiri
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: style.bgColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(style.icon, color: style.iconColor, size: 24),
              ),
              const SizedBox(width: 12),

              // Detail Tengah
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            note.displayTitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF0F172A),
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        GestureDetector(
                          onTap: onFavoriteToggle,
                          child: Icon(
                            note.isFavorite
                                ? Icons.favorite
                                : Icons.favorite_border,
                            size: 20,
                            color: note.isFavorite
                                ? const Color(0xFFEF4444)
                                : const Color(0xFF64748B),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      note.lecturerName ?? 'Dosen Pengampu',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        color: Color(0xFF64748B),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        const Icon(
                          Icons.star_rounded,
                          size: 16,
                          color: Color(0xFFF59E0B),
                        ),
                        const SizedBox(width: 3),
                        Text(
                          note.avgRating.toStringAsFixed(1),
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFFF59E0B),
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Icon(
                          Icons.download_rounded,
                          size: 15,
                          color: Color(0xFF64748B),
                        ),
                        const SizedBox(width: 3),
                        Text(
                          '${note.downloadsCount}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Color(0xFF64748B),
                          ),
                        ),
                        const SizedBox(width: 8),
                        // Expanded + ellipsis menjaga baris tetap muat
                        // pada layar sempit maupun teks yang diperbesar.
                        Expanded(
                          child: Text(
                            note.fullFormattedDate,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.right,
                            style: const TextStyle(
                              fontSize: 11,
                              color: Color(0xFF94A3B8),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: style.badgeBg,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            note.fileType.toUpperCase(),
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: style.badgeText,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  _NoteVisualStyle _getVisualStyle(String fileType) {
    switch (fileType.toLowerCase()) {
      case 'ppt':
      case 'pptx':
        return const _NoteVisualStyle(
          icon: Icons.science_outlined,
          iconColor: Color(0xFF7C3AED),
          bgColor: Color(0xFFF3E8FF),
          badgeBg: Color(0xFFDBEAFE),
          badgeText: Color(0xFF2563EB),
        );
      case 'doc':
      case 'docx':
        return const _NoteVisualStyle(
          icon: Icons.code_rounded,
          iconColor: Color(0xFF059669),
          bgColor: Color(0xFFD1FAE5),
          badgeBg: Color(0xFFFEF3C7),
          badgeText: Color(0xFFD97706),
        );
      case 'xlsx':
        return const _NoteVisualStyle(
          icon: Icons.table_chart_outlined,
          iconColor: Color(0xFF16A34A),
          bgColor: Color(0xFFDCFCE7),
          badgeBg: Color(0xFFDCFCE7),
          badgeText: Color(0xFF15803D),
        );
      default:
        return const _NoteVisualStyle(
          icon: Icons.calculate_outlined,
          iconColor: Color(0xFF2563EB),
          bgColor: Color(0xFFDBEAFE),
          badgeBg: Color(0xFFDCFCE7),
          badgeText: Color(0xFF16A34A),
        );
    }
  }
}

class _NoteVisualStyle {
  final IconData icon;
  final Color iconColor;
  final Color bgColor;
  final Color badgeBg;
  final Color badgeText;

  const _NoteVisualStyle({
    required this.icon,
    required this.iconColor,
    required this.bgColor,
    required this.badgeBg,
    required this.badgeText,
  });
}

/// Kartu Kategori pada Halaman My Notes.
/// Hanya menampilkan gambar, nama kategori, dan tanggal dibuat.
class CategoryBannerCard extends StatelessWidget {
  final NoteCategory category;
  final VoidCallback onTap;

  const CategoryBannerCard({
    super.key,
    required this.category,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 185,
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Gambar latar kategori dari aset desain My Notes.
              Image.asset(
                category.imagePath,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFF2563EB), Color(0xFF0F172A)],
                    ),
                  ),
                ),
              ),
              // Overlay gelap agar nama kategori dan tanggal tetap terbaca.
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.transparent, Color(0xCC000000)],
                    stops: [0.4, 1],
                  ),
                ),
              ),
              Positioned(
                left: 16,
                right: 16,
                bottom: 16,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      category.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      category.formattedDate,
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFFE2E8F0),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
