import 'package:flutter/material.dart';
import '../models/reading.dart';
import '../services/reading_service.dart';
import '../utils/notes_repository.dart';
import '../utils/reading_data.dart';

// CRUD Lengkap Resource 1: Notes Read (/api/v1/readings)
// Mendukung ListView.builder & GridView.builder, anti-duplikat, dan sinkron Statistik.
class ReadingBoardScreen extends StatefulWidget {
  const ReadingBoardScreen({super.key});

  @override
  State<ReadingBoardScreen> createState() => _ReadingBoardScreenState();
}

class _ReadingBoardScreenState extends State<ReadingBoardScreen> {
  List<Reading> _items = [];
  bool _isLoading = true;
  String _selectedFilter = 'Semua';

  static const _statuses = ['Belum Dibaca', 'Sedang Dipelajari', 'Selesai'];
  static const _filters = [
    'Semua',
    'Belum Dibaca',
    'Sedang Dipelajari',
    'Selesai',
  ];

  @override
  void initState() {
    super.initState();
    _loadReadings();
  }

  void _snack(String text, {bool error = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(text),
        backgroundColor: error ? Colors.red.shade700 : Colors.green.shade700,
      ));
  }

  String _fmt(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  // Samakan status lama "Sedang Dibaca" menjadi "Sedang Dipelajari" agar sinkron
  String _normStatus(String s) =>
      s == 'Sedang Dibaca' ? 'Sedang Dipelajari' : s;

  Color _statusColor(String status) {
    final s = _normStatus(status);
    if (s == 'Selesai') return const Color(0xFF10B981);
    if (s == 'Sedang Dipelajari') return const Color(0xFFF59E0B);
    return const Color(0xFF3B82F6);
  }

  // READ: GET /api/v1/readings
  Future<void> _loadReadings() async {
    setState(() => _isLoading = true);
    try {
      final data = await ReadingService.getAll();
      readingList = List.from(data);
    } catch (_) {
      // Data preview hanya diisi jika readingList masih kosong (tidak me-reset)
      if (readingList.isEmpty) {
        readingList = [
          Reading(
            id: 1,
            noteTitle: NotesRepository.notes.isNotEmpty
                ? NotesRepository.notes.first.displayTitle
                : 'Sorting Algorithms',
            status: 'Sedang Dipelajari',
            progress: 50,
            targetDate: DateTime.now().add(const Duration(days: 3)),
          ),
          Reading(
            id: 2,
            noteTitle: NotesRepository.notes.length > 1
                ? NotesRepository.notes[1].displayTitle
                : 'Dasar Flutter & REST API',
            status: 'Selesai',
            progress: 100,
            targetDate: DateTime.now().add(const Duration(days: 7)),
          ),
        ];
      }
    }
    if (!mounted) return;
    setState(() {
      _items = List.from(readingList);
      _isLoading = false;
    });
  }

  // CREATE (POST) / UPDATE (PUT) lewat AlertDialog (dropdown anti-duplikat + kalender)
  Future<void> _openForm({Reading? existing}) async {
    final isEdit = existing != null;
    final used = _items
        .where((e) => !isEdit || e.id != existing.id)
        .map((e) => e.noteTitle.trim().toLowerCase())
        .toSet();

    final titles = NotesRepository.notes
        .where((n) => n.status == 'active')
        .map((n) => n.displayTitle)
        .toSet()
        .where((t) => !used.contains(t.trim().toLowerCase()))
        .toList();

    if (isEdit && !titles.contains(existing.noteTitle)) {
      titles.insert(0, existing.noteTitle);
    }
    if (titles.isEmpty) {
      _snack('Semua catatan di TuNotes sudah ada di Notes Read.', error: true);
      return;
    }

    String title =
        isEdit && titles.contains(existing.noteTitle) ? existing.noteTitle : titles.first;
    final normEditStatus = isEdit ? _normStatus(existing.status) : _statuses.first;
    String status =
        _statuses.contains(normEditStatus) ? normEditStatus : _statuses.first;
    DateTime date =
        existing?.targetDate ?? DateTime.now().add(const Duration(days: 7));

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (_, setDlg) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          title: Text(isEdit ? 'Ubah Notes Read' : 'Tambah Notes Read'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                DropdownButtonFormField<String>(
                  initialValue: title,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Pilih Catatan TuNotes',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.description_outlined),
                  ),
                  items: titles
                      .map((t) => DropdownMenuItem(
                            value: t,
                            child: Text(t, overflow: TextOverflow.ellipsis),
                          ))
                      .toList(),
                  onChanged: (v) => v != null ? setDlg(() => title = v) : null,
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  initialValue: status,
                  decoration: const InputDecoration(
                    labelText: 'Status Baca',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.flag_outlined),
                  ),
                  items: _statuses
                      .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                      .toList(),
                  onChanged: (v) => v != null ? setDlg(() => status = v) : null,
                ),
                const SizedBox(height: 10),
                InkWell(
                  onTap: () async {
                    final pick = await showDatePicker(
                      context: ctx,
                      initialDate: date,
                      firstDate: DateTime(2024),
                      lastDate: DateTime(2030),
                    );
                    if (pick != null) setDlg(() => date = pick);
                  },
                  child: InputDecorator(
                    decoration: const InputDecoration(
                      labelText: 'Target Tanggal',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.calendar_today_outlined),
                    ),
                    child: Text(_fmt(date)),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(isEdit ? 'Simpan' : 'Tambah'),
            ),
          ],
        ),
      ),
    );
    if (ok != true) return;

    final progress =
        status == 'Selesai' ? 100 : (status == 'Sedang Dipelajari' ? 50 : 0);
    final payload = Reading(
      id: existing?.id ?? DateTime.now().millisecondsSinceEpoch,
      noteTitle: title,
      status: status,
      progress: progress,
      targetDate: date,
    );

    try {
      isEdit
          ? await ReadingService.update(existing.id, payload)
          : await ReadingService.create(payload);
      _snack(isEdit ? 'Notes Read diperbarui!' : 'Notes Read ditambahkan!');
      await _loadReadings();
    } catch (_) {
      setState(() {
        if (isEdit) {
          final i = _items.indexWhere((e) => e.id == existing.id);
          if (i != -1) _items[i] = payload;
        } else {
          _items.insert(0, payload);
        }
        readingList = List.from(_items);
      });
      _snack(isEdit ? 'Diperbarui (preview)' : 'Ditambahkan (preview)');
    }
  }

  // DELETE dengan AlertDialog konfirmasi
  Future<void> _confirmDelete(Reading item) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Notes Read?'),
        content: Text('Hapus "${item.noteTitle}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (ok != true) return;

    try {
      await ReadingService.delete(item.id);
      _snack('Notes Read dihapus!');
      await _loadReadings();
    } catch (_) {
      setState(() {
        _items.removeWhere((e) => e.id == item.id);
        readingList = List.from(_items);
      });
      _snack('Dihapus (preview)');
    }
  }

  Widget _statBox(String label, int count, Color color, IconData icon) =>
      Expanded(
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Column(
            children: [
              Icon(icon, color: color, size: 22),
              const SizedBox(height: 4),
              Text('$count',
                  style: TextStyle(
                      fontSize: 18, fontWeight: FontWeight.w800, color: color)),
              Text(label,
                  style:
                      const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis),
            ],
          ),
        ),
      );

  Widget _card(Reading item) {
    final status = _normStatus(item.status);
    final color = _statusColor(status);
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(Icons.menu_book_rounded, color: color, size: 20),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(item.noteTitle,
                    style: const TextStyle(
                        fontSize: 14.5, fontWeight: FontWeight.w700),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis),
              ),
              IconButton(
                icon: const Icon(Icons.edit_outlined, size: 20),
                onPressed: () => _openForm(existing: item),
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline,
                    size: 20, color: Colors.red),
                onPressed: () => _confirmDelete(item),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(status,
                    style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: color)),
              ),
              const Spacer(),
              const Icon(Icons.calendar_today_outlined,
                  size: 13, color: Color(0xFF64748B)),
              const SizedBox(width: 4),
              Text(item.targetDate != null ? _fmt(item.targetDate!) : '-',
                  style:
                      const TextStyle(fontSize: 12, color: Color(0xFF64748B))),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: item.progress / 100,
              minHeight: 7,
              backgroundColor: const Color(0xFFE2E8F0),
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Align(
            alignment: Alignment.centerRight,
            child: Text('${item.progress}%',
                style: TextStyle(
                    fontSize: 11.5, fontWeight: FontWeight.w700, color: color)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final total = _items.length;
    final done = _items.where((e) => _normStatus(e.status) == 'Selesai').length;
    final learning = _items
        .where((e) => _normStatus(e.status) == 'Sedang Dipelajari')
        .length;
    final filtered = _selectedFilter == 'Semua'
        ? _items
        : _items
            .where((e) => _normStatus(e.status) == _selectedFilter)
            .toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text('Notes Read'),
        actions: [
          IconButton(
            icon: const Icon(Icons.bar_chart_rounded),
            onPressed: () => Navigator.pushNamed(context, '/reading-stats'),
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadReadings,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(),
        icon: const Icon(Icons.add),
        label: const Text('Tambah'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadReadings,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Row(
                    children: [
                      _statBox('Total', total, const Color(0xFF3B82F6),
                          Icons.menu_book_rounded),
                      const SizedBox(width: 8),
                      _statBox('Dipelajari', learning, const Color(0xFFF59E0B),
                          Icons.timelapse_rounded),
                      const SizedBox(width: 8),
                      _statBox('Selesai', done, const Color(0xFF10B981),
                          Icons.check_circle_rounded),
                    ],
                  ),
                  const SizedBox(height: 14),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: _filters
                          .map((f) => Padding(
                                padding: const EdgeInsets.only(right: 8),
                                child: ChoiceChip(
                                  label: Text(f),
                                  selected: _selectedFilter == f,
                                  onSelected: (_) =>
                                      setState(() => _selectedFilter = f),
                                ),
                              ))
                          .toList(),
                    ),
                  ),
                  const SizedBox(height: 14),
                  if (filtered.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 40),
                      child: Center(
                          child: Text('Belum ada catatan di status ini.')),
                    )
                  else
                    LayoutBuilder(
                      builder: (_, c) => c.maxWidth >= 650
                          ? GridView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: filtered.length,
                              gridDelegate:
                                  const SliverGridDelegateWithMaxCrossAxisExtent(
                                maxCrossAxisExtent: 420,
                                mainAxisExtent: 162,
                                crossAxisSpacing: 12,
                              ),
                              itemBuilder: (_, i) => _card(filtered[i]),
                            )
                          : ListView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: filtered.length,
                              itemBuilder: (_, i) => _card(filtered[i]),
                            ),
                    ),
                ],
              ),
            ),
    );
  }
}
