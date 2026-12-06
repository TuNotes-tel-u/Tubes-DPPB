import 'package:flutter/material.dart';
import '../models/reading.dart';

/// Kartu satu catatan bacaan. Dipakai di tampilan list (HP) dan grid (layar lebar).
class ReadingCard extends StatelessWidget {
  final Reading reading;
  final VoidCallback onDetail;
  final VoidCallback onChangeStatus;
  final VoidCallback onDelete;

  const ReadingCard({
    super.key,
    required this.reading,
    required this.onDetail,
    required this.onChangeStatus,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final statusColor = reading.status == 'Selesai'
        ? Colors.green
        : reading.status == 'Sedang Dibaca'
            ? Colors.orange
            : Colors.blue;

    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Stack(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: 28),
                  child: Text(
                    reading.noteTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Kategori: ${reading.category}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  'Mata Kuliah: ${reading.course}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        reading.status,
                        style: TextStyle(
                          color: statusColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Text('${reading.progress}%'),
                  ],
                ),
                const SizedBox(height: 6),
                LinearProgressIndicator(
                  value: reading.progress / 100,
                  color: statusColor,
                  backgroundColor: Colors.grey.shade200,
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    OutlinedButton(
                      onPressed: onDetail,
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                      ),
                      child: const Text('Detail'),
                    ),
                    OutlinedButton(
                      onPressed: onChangeStatus,
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                      ),
                      child: const Text('Ubah Status'),
                    ),
                    TextButton(
                      onPressed: onDelete,
                      child: const Text(
                        'Hapus',
                        style: TextStyle(color: Colors.red),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            Positioned(
              top: 0,
              right: 0,
              child: Icon(Icons.bookmark, color: statusColor, size: 20),
            ),
          ],
        ),
      ),
    );
  }
}
