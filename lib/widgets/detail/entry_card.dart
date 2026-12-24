import 'package:flutter/material.dart';

import '../../models/tunotes_models.dart';
import '../../theme/app_theme.dart';
import '../../utils/date_format_id.dart';

/// Satu baris catatan atau tugas pada halaman detail mata kuliah.
class EntryCard extends StatelessWidget {
  final CourseEntry entry;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  /// Hanya untuk tugas.
  final VoidCallback? onToggleDone;

  const EntryCard({
    super.key,
    required this.entry,
    required this.onTap,
    required this.onEdit,
    required this.onDelete,
    this.onToggleDone,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 10),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.only(left: 12, right: 4),
        leading: onToggleDone == null
            ? const Icon(Icons.description_outlined, color: kPrimary)
            : IconButton(
                tooltip: entry.isDone ? 'Tandai belum' : 'Tandai selesai',
                onPressed: onToggleDone,
                icon: Icon(
                  entry.isDone
                      ? Icons.check_circle_rounded
                      : Icons.radio_button_unchecked_rounded,
                  color: entry.isDone ? kSuccess : kTextSecondary,
                ),
              ),
        title: Text(
          entry.title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            decoration: entry.isDone ? TextDecoration.lineThrough : null,
          ),
        ),
        subtitle: Text(
          '${entry.isHomework ? 'Tenggat ' : ''}${formatDateId(entry.date)}',
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              tooltip: 'Edit',
              onPressed: onEdit,
              icon: const Icon(Icons.edit_rounded, color: kPrimary, size: 20),
            ),
            IconButton(
              tooltip: 'Hapus',
              onPressed: onDelete,
              icon: const Icon(
                Icons.delete_outline_rounded,
                color: kError,
                size: 20,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
