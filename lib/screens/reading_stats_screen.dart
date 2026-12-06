import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../utils/reading_data.dart';

class ReadingStatsScreen extends StatelessWidget {
  const ReadingStatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final total = readingList.length;
    final unread = readingList.where((r) => r.status == 'Belum Dibaca').length;
    final learning =
        readingList.where((r) => r.status == 'Sedang Dibaca').length;
    final completed = readingList.where((r) => r.status == 'Selesai').length;

    return Scaffold(
      backgroundColor: kBackground,
      appBar: AppBar(title: const Text('Statistik Catatan')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          statItem('Total Catatan', total, Colors.blue),
          statItem('Belum Dibaca', unread, Colors.red),
          statItem('Sedang Dibaca', learning, Colors.orange),
          statItem('Selesai', completed, Colors.green),
        ],
      ),
    );
  }

  Widget statItem(String title, int count, Color color) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        title: Text(title),
        trailing: Text(
          '$count',
          style: TextStyle(
            color: color,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
