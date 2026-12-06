import 'package:flutter/material.dart';
import '../models/reading.dart';
import '../theme/app_theme.dart';
import '../utils/reading_data.dart';
import '../widgets/reading_card.dart';
import '../widgets/stat_card.dart';
import '../widgets/status_tab.dart';

class ReadingBoardScreen extends StatefulWidget {
  const ReadingBoardScreen({super.key});

  @override
  State<ReadingBoardScreen> createState() => _ReadingBoardScreenState();
}

class _ReadingBoardScreenState extends State<ReadingBoardScreen> {
  static const String allCourses = 'Semua Mata Kuliah';

  final searchController = TextEditingController();

  String selectedStatus = 'Semua';
  String selectedCourse = allCourses;

  // Struktur non-linear: Map<status, List<Reading>>
  Map<String, List<Reading>> get groupedReadings {
    final Map<String, List<Reading>> grouped = {
      'Belum Dibaca': [],
      'Sedang Dibaca': [],
      'Selesai': [],
    };

    for (final reading in readingList) {
      grouped[reading.status]?.add(reading);
    }

    return grouped;
  }

  // Memfilter catatan berdasarkan judul, status, dan mata kuliah
  List<Reading> get filteredReadings {
    final readings = selectedStatus == 'Semua'
        ? readingList
        : groupedReadings[selectedStatus] ?? [];

    return readings.where((reading) {
      final cocokJudul = reading.noteTitle
          .toLowerCase()
          .contains(searchController.text.toLowerCase());

      final cocokCourse =
          selectedCourse == allCourses || reading.course == selectedCourse;

      return cocokJudul && cocokCourse;
    }).toList();
  }

  void showMessage(String message, {SnackBarAction? action}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message), action: action));
  }

  Future<void> addReading() async {
    final result =
        await Navigator.pushNamed<Reading>(context, '/reading-form');

    if (!mounted) return;

    if (result != null) {
      setState(() {
        readingList.add(result);
      });
      showMessage('Catatan berhasil ditambahkan');
    }
  }

  Future<void> deleteReading(Reading reading) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Hapus Catatan'),
          content: Text('Yakin ingin menghapus "${reading.noteTitle}"?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              style: ElevatedButton.styleFrom(backgroundColor: kError),
              child: const Text('Hapus'),
            ),
          ],
        );
      },
    );

    if (!mounted || confirm != true) return;

    final index = readingList.indexOf(reading);
    if (index == -1) return;

    setState(() {
      readingList.removeAt(index);
    });

    showMessage(
      'Catatan berhasil dihapus',
      action: SnackBarAction(
        label: 'UNDO',
        onPressed: () {
          if (!mounted) return;
          setState(() {
            final at = index > readingList.length ? readingList.length : index;
            readingList.insert(at, reading);
          });
        },
      ),
    );
  }

  void changeStatus(Reading reading) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) {
        final statuses = ['Belum Dibaca', 'Sedang Dibaca', 'Selesai'];

        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Ubah Status Catatan',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                ...statuses.map((status) {
                  return ListTile(
                    title: Text(status),
                    trailing: reading.status == status
                        ? const Icon(Icons.check, color: kPrimary)
                        : null,
                    onTap: () {
                      setState(() {
                        reading.status = status;
                        reading.progress = status == 'Selesai'
                            ? 100
                            : status == 'Sedang Dibaca'
                                ? 50
                                : 0;
                      });

                      Navigator.pop(sheetContext);
                      showMessage('Status catatan berhasil diubah');
                    },
                  );
                }),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget buildCard(Reading reading) {
    return ReadingCard(
      reading: reading,
      onDetail: () {
        Navigator.pushNamed(context, '/reading-detail', arguments: reading);
      },
      onChangeStatus: () => changeStatus(reading),
      onDelete: () => deleteReading(reading),
    );
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final total = readingList.length;
    final selesai = groupedReadings['Selesai']!.length;

    final courses = readingList.map((r) => r.course).toSet().toList();

    if (selectedCourse != allCourses && !courses.contains(selectedCourse)) {
      selectedCourse = allCourses;
    }

    final isWide = MediaQuery.of(context).size.width >= 600;
    final readings = filteredReadings;

    return Scaffold(
      backgroundColor: kBackground,
      appBar: AppBar(
        title: const Text('Notes Read'),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: () => Navigator.pushNamed(context, '/reading-stats'),
            tooltip: 'Statistik',
            icon: const Icon(Icons.bar_chart),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Board Catatan Kuliah',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),
              const Text(
                'Atur, baca, dan pantau progres catatan kuliahmu dengan lebih visual.',
                style: TextStyle(color: kTextSecondary),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: StatCard(
                      title: 'Total Catatan',
                      value: total,
                      icon: Icons.menu_book,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: StatCard(
                      title: 'Selesai',
                      value: selesai,
                      icon: Icons.check_circle,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextField(
                controller: searchController,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: 'Cari catatan bacaan...',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: IconButton(
                    onPressed: () {
                      searchController.clear();
                      setState(() {});
                    },
                    icon: const Icon(Icons.close),
                  ),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: kBorder),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: kBorder),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      key: ValueKey(selectedCourse),
                      initialValue: selectedCourse,
                      isExpanded: true,
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: Colors.white,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 12,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: kBorder),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: kBorder),
                        ),
                      ),
                      items: [
                        const DropdownMenuItem(
                          value: allCourses,
                          child: Text(allCourses),
                        ),
                        ...courses.map((course) {
                          return DropdownMenuItem(
                            value: course,
                            child: Text(
                              course,
                              overflow: TextOverflow.ellipsis,
                            ),
                          );
                        }),
                      ],
                      onChanged: (value) {
                        setState(() {
                          selectedCourse = value ?? allCourses;
                        });
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  SizedBox(
                    height: 48,
                    child: ElevatedButton.icon(
                      onPressed: addReading,
                      icon: const Icon(Icons.add),
                      label: const Text('Tambah'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              const Text(
                'Status Catatan',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final status in [
                    'Semua',
                    'Belum Dibaca',
                    'Sedang Dibaca',
                    'Selesai',
                  ])
                    StatusTab(
                      label: status,
                      selected: selectedStatus == status,
                      onTap: () => setState(() => selectedStatus = status),
                    ),
                ],
              ),
              const SizedBox(height: 14),
              if (readings.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(30),
                  child: Center(child: Text('Catatan tidak ditemukan')),
                )
              else if (isWide)
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: readings.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 4,
                    mainAxisExtent: 276,
                  ),
                  itemBuilder: (context, index) => buildCard(readings[index]),
                )
              else
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: readings.length,
                  itemBuilder: (context, index) => buildCard(readings[index]),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
