import 'package:flutter/material.dart';
import '../models/reading.dart';
import '../services/api_client.dart';
import '../services/reading_service.dart';
import '../utils/api_error.dart';
import '../widgets/load_state.dart';

// Statistik Notes Read, dihitung dari data GET /readings.
class ReadingStatsScreen extends StatefulWidget {
  const ReadingStatsScreen({super.key});

  @override
  State<ReadingStatsScreen> createState() => _ReadingStatsScreenState();
}

class _ReadingStatsScreenState extends State<ReadingStatsScreen> {
  List<Reading>? _readings;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _errorMessage = null);
    try {
      final data = await ReadingService.getAll();
      if (mounted) setState(() => _readings = data);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _errorMessage = e.message);
      handleApiError(context, e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final readings = _readings;
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(title: const Text('Statistik Notes Read')),
      body: readings == null
          ? Center(
              child: LoadingOrError(
                errorMessage: _errorMessage,
                onRetry: _load,
              ),
            )
          : _buildStats(readings),
    );
  }

  Widget _buildStats(List<Reading> readings) {
    final total = readings.length;
    final unread = readings.where((r) => r.status == 'Belum Dibaca').length;
    final learning = readings
        .where((r) =>
            r.status == 'Sedang Dipelajari' || r.status == 'Sedang Dibaca')
        .length;
    final done = readings.where((r) => r.status == 'Selesai').length;
    final pct = total == 0 ? 0.0 : done / total;

    return ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFF2563EB),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Progress Selesai',
                    style: TextStyle(color: Colors.white70, fontSize: 13)),
                Text('${(pct * 100).round()}%',
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 32,
                        fontWeight: FontWeight.w800)),
                const SizedBox(height: 8),
                LinearProgressIndicator(
                  value: pct,
                  minHeight: 8,
                  backgroundColor: Colors.white24,
                  color: Colors.white,
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          _tile('Total Catatan', total, const Color(0xFF3B82F6), Icons.menu_book_rounded),
          _tile('Belum Dibaca', unread, const Color(0xFFEF4444), Icons.bookmark_border_rounded),
          _tile('Sedang Dipelajari', learning, const Color(0xFFF59E0B), Icons.timelapse_rounded),
          _tile('Selesai', done, const Color(0xFF10B981), Icons.check_circle_rounded),
        ],
    );
  }

  Widget _tile(String title, int count, Color color, IconData icon) => Card(
        elevation: 0,
        margin: const EdgeInsets.only(bottom: 10),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: Color(0xFFE2E8F0)),
        ),
        child: ListTile(
          leading: CircleAvatar(
            backgroundColor: color.withValues(alpha: 0.12),
            child: Icon(icon, color: color),
          ),
          title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
          trailing: Text('$count',
              style: TextStyle(
                  fontSize: 20, fontWeight: FontWeight.w800, color: color)),
        ),
      );
}
