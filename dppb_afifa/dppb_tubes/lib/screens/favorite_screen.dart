import 'package:flutter/material.dart';
import '../models/note_model.dart';
import '../utils/notes_repository.dart';

// Halaman Favorit (halaman ke-4 milik Afifa):
// Menampilkan catatan TuNotes yang ditandai ikon hati (isFavorite = true).
class FavoriteScreen extends StatefulWidget {
  const FavoriteScreen({super.key});

  @override
  State<FavoriteScreen> createState() => _FavoriteScreenState();
}

class _FavoriteScreenState extends State<FavoriteScreen> {
  // Mengubah status favorit lalu menampilkan notifikasi SnackBar
  void _toggleFavorite(Note note) {
    setState(() => note.isFavorite = !note.isFavorite);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            note.isFavorite
                ? '"${note.displayTitle}" ditambahkan ke Favorit'
                : '"${note.displayTitle}" dihapus dari Favorit',
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    // Ambil semua catatan aktif yang sudah ditandai favorit
    final favorites = NotesRepository.notes
        .where((n) => n.status == 'active' && n.isFavorite)
        .toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(title: const Text('Favorit')),
      body: favorites.isEmpty
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.favorite_border, size: 52, color: Colors.grey),
                    SizedBox(height: 10),
                    Text(
                      'Belum ada catatan favorit.\nKlik ikon hati pada catatan untuk menyimpannya di sini.',
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: favorites.length,
              itemBuilder: (_, index) {
                final note = favorites[index];
                return Card(
                  elevation: 0,
                  margin: const EdgeInsets.only(bottom: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                    side: const BorderSide(color: Color(0xFFE2E8F0)),
                  ),
                  child: ListTile(
                    // Klik kartu untuk membuka halaman detail kategori catatan
                    onTap: () async {
                      await Navigator.pushNamed(
                        context,
                        '/detail-my-notes',
                        arguments: note.displayCategory,
                      );
                      if (mounted) setState(() {});
                    },
                    leading: const CircleAvatar(
                      backgroundColor: Color(0xFFFEE2E2),
                      child: Icon(Icons.favorite, color: Colors.red),
                    ),
                    title: Text(
                      note.displayTitle,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    subtitle:
                        Text('${note.courseName} • ${note.displayCategory}'),
                    trailing: IconButton(
                      icon: const Icon(Icons.favorite, color: Colors.red),
                      tooltip: 'Hapus dari Favorit',
                      onPressed: () => _toggleFavorite(note),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
